// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

/// The Ember mug tab: finding the mug, then its temperature and controls.
struct EmberMugSection: View {
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var service = EmberMugService.shared
    var collapsible = true

    private var text: EmberMugStrings { FeatureStrings.emberMug(l10n.language) }
    private var reading: EmberMugSupport.Reading { service.reading }

    var body: some View {
        PanelSection(.emberMug, title: text.pageTitle, collapsible: collapsible) {
            VStack(alignment: .leading, spacing: 10) {
                switch service.phase {
                case .idle: idle
                case .searching: searching
                case .connecting: progress(text.connecting)
                case .waiting:
                    progress(text.waiting)
                    linkButton(text.disconnect, action: service.disconnect)
                case .connected: connected
                }
                if let problem = service.problem { problemRow(problem) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .panelCard()
            .onAppear { service.refresh() }
        }
    }

    // MARK: Finding it

    @ViewBuilder
    private var idle: some View {
        if service.hasRememberedMug {
            Button(text.connect, action: service.reconnect)
                .controlSize(.small)
        } else {
            caption(text.findHint)
            Button(action: service.search) {
                Label(text.find, systemImage: "magnifyingglass")
            }
            .controlSize(.small)
        }
    }

    @ViewBuilder
    private var searching: some View {
        ForEach(service.found) { mug in
            HStack(spacing: 6) {
                Image(systemName: "mug")
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 16)
                Text(mug.name)
                    .font(.system(size: 11.5, weight: .medium))
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer(minLength: 4)
                Button(text.connect) { service.connect(to: mug.id) }
                    .controlSize(.small)
                    .accessibilityLabel("\(text.connect): \(mug.name)")
            }
        }
        if service.found.isEmpty { progress(text.searching) }
        linkButton(FeatureStrings.clipboard(l10n.language).cancel, action: service.cancelSearch)
    }

    // MARK: Using it

    @ViewBuilder
    private var connected: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(currentText)
                    .font(.system(size: 24, weight: .semibold, design: .rounded).monospacedDigit())
                    .lineLimit(1)
                if let state = reading.liquidState.map(text.label(for:)) {
                    Text(state)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 4) {
                if let name = reading.name {
                    Text(name)
                        .font(.system(size: 11.5, weight: .medium))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                if let percent = reading.batteryPercent { battery(percent) }
            }
        }
        Divider()
        HStack(spacing: 6) {
            Text(text.keepWarm)
                .font(.system(size: 11.5, weight: .medium))
                .lineLimit(1)
            Spacer(minLength: 4)
            Text(EmberMugSupport.text(service.restingTarget, fahrenheit: reading.usesFahrenheit))
                .font(.system(size: 10.5, weight: .semibold).monospacedDigit())
                .foregroundStyle(reading.isKeepingWarm ? .secondary : .tertiary)
            Toggle(text.keepWarm, isOn: Binding(get: { reading.isKeepingWarm }, set: service.setKeepsWarm))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
        }
        Slider(value: targetBinding, in: EmberMugSupport.targetRange(fahrenheit: reading.usesFahrenheit))
            .controlSize(.small)
            .disabled(!reading.isKeepingWarm)
            .accessibilityLabel(text.target)
            .accessibilityValue(EmberMugSupport.text(service.restingTarget, fahrenheit: reading.usesFahrenheit))
        if let light = reading.light {
            Divider()
            lightRow(light)
        }
        Divider()
        linkButton(text.disconnect, action: service.disconnect)
            .help(text.oneDevice)
    }

    private var currentText: String {
        reading.current.map { EmberMugSupport.text($0, fahrenheit: reading.usesFahrenheit) } ?? "-"
    }

    private var targetBinding: Binding<Double> {
        let fahrenheit = reading.usesFahrenheit
        return Binding(
            get: { EmberMugSupport.degrees(service.restingTarget, fahrenheit: fahrenheit) },
            set: { service.setTarget(EmberMugSupport.hundredths($0, fahrenheit: fahrenheit)) })
    }

    private func battery(_ percent: Int) -> some View {
        HStack(spacing: 4) {
            Image(systemName: reading.isCharging ? "bolt.fill" : batterySymbol(percent))
                .font(.system(size: 10, weight: .semibold))
            Text("\(percent)%")
                .font(.system(size: 10.5, weight: .semibold).monospacedDigit())
        }
        .foregroundStyle(percent <= 15 && !reading.isCharging ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(reading.isCharging ? "\(text.battery), \(text.charging)" : text.battery)
        .accessibilityValue("\(percent)%")
    }

    private func batterySymbol(_ percent: Int) -> String {
        switch percent {
        case ..<13: return "battery.0percent"
        case ..<38: return "battery.25percent"
        case ..<63: return "battery.50percent"
        case ..<88: return "battery.75percent"
        default: return "battery.100percent"
        }
    }

    private func lightRow(_ current: EmberMugSupport.Light) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text.lightColor)
                .font(.system(size: 11.5, weight: .medium))
            HStack(spacing: 0) {
                ForEach(Array(EmberMugSupport.Light.presets.enumerated()), id: \.offset) { index, light in
                    let selected = light.sameColor(as: current)
                    if index > 0 { Spacer(minLength: 2) }
                    Button { service.setLight(light) } label: {
                        Circle()
                            .fill(Color(light))
                            .overlay(Circle().strokeBorder(Color.primary.opacity(0.18), lineWidth: 0.7))
                            .frame(width: 16, height: 16)
                            .padding(3)
                            .overlay(Circle().strokeBorder(selected ? Color.accentColor : .clear, lineWidth: 1.5))
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(NSColor(Color(light)).accessibilityName)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }

    // MARK: Pieces

    private func progress(_ message: String) -> some View {
        HStack(spacing: 8) {
            ProgressView().controlSize(.small)
            caption(message)
        }
    }

    private func caption(_ message: String) -> some View {
        Text(message)
            .font(.system(size: 10.5))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func linkButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.link)
            .font(.system(size: 10.5, weight: .medium))
    }

    @ViewBuilder
    private func problemRow(_ problem: EmberMugService.Problem) -> some View {
        Text(message(for: problem))
            .font(.system(size: 10.5))
            .foregroundStyle(.orange)
            .fixedSize(horizontal: false, vertical: true)
        if problem == .notAllowed {
            linkButton(l10n.s.permissionOpenSettings, action: service.openBluetoothPrivacySettings)
        }
    }

    private func message(for problem: EmberMugService.Problem) -> String {
        switch problem {
        case .bluetoothOff: return text.bluetoothOff
        case .notAllowed: return text.notAllowed
        case .unsupported: return FeatureStrings.bluetoothSleep(l10n.language).unsupported
        case .notFound: return text.notFound
        case .connectionFailed: return text.connectionFailed
        case .changeRefused: return text.changeRefused
        }
    }
}

private extension Color {
    init(_ light: EmberMugSupport.Light) {
        self.init(.sRGB, red: Double(light.red) / 255, green: Double(light.green) / 255,
                  blue: Double(light.blue) / 255)
    }
}
