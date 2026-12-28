// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// What an Ember mug says over Bluetooth and how it is asked to change, kept
/// free of CoreBluetooth and AppKit so it can be tested directly.
///
/// Ember publishes no protocol. The identifiers and layouts here are the ones
/// documented by the community projects orlopau/ember-mug and
/// sopelj/python-ember-mug.
enum EmberMugSupport {
    /// The mugs and cups, then the two identifiers the travel mug has used.
    static let serviceUUIDs = [
        "FC543622-236C-4C94-8FA9-944A3E5353FA",
        "FC543621-236C-4C94-8FA9-944A3E5353FA",
        "FC5421A1-236C-4C94-8FA9-944A3E5353FA",
    ]

    private static let manufacturerID = 0x03C1

    /// The values Vorssaint reads or writes. The raw value is the number
    /// inside the characteristic's identifier.
    enum Field: UInt16, CaseIterable {
        case name = 0x01
        case currentTemperature = 0x02
        case targetTemperature = 0x03
        case temperatureUnit = 0x04
        case battery = 0x07
        case liquidState = 0x08
        case pushEvent = 0x12
        case light = 0x14

        var uuidString: String {
            String(format: "FC54%04X-236C-4C94-8FA9-944A3E5353FA", Int(rawValue))
        }

        init?(uuidString: String) {
            guard let field = Self.allCases.first(where: {
                $0.uuidString.caseInsensitiveCompare(uuidString) == .orderedSame
            }) else { return nil }
            self = field
        }

        /// Everything worth reading; events only ever arrive on their own.
        static let readable = allCases.filter { $0 != .pushEvent }
    }

    enum LiquidState: UInt8 {
        case standby, empty, filling, cold, cooling, heating, atTarget, warm
    }

    struct Light: Equatable, Hashable {
        var red, green, blue: UInt8
        var alpha: UInt8 = 255

        /// Alpha is brightness on the mug, so two lights are the same color
        /// whatever theirs is.
        func sameColor(as other: Light) -> Bool {
            red == other.red && green == other.green && blue == other.blue
        }

        static let presets = [
            Light(red: 255, green: 255, blue: 255),
            Light(red: 255, green: 40, blue: 30),
            Light(red: 255, green: 130, blue: 0),
            Light(red: 255, green: 210, blue: 0),
            Light(red: 40, green: 220, blue: 70),
            Light(red: 0, green: 200, blue: 220),
            Light(red: 30, green: 90, blue: 255),
            Light(red: 170, green: 60, blue: 255),
        ]
    }

    // MARK: Readings

    /// The mug as last heard. Temperatures stay in the mug's own hundredths
    /// of a degree Celsius, so nothing is lost before it is shown.
    struct Reading: Equatable {
        var name: String?
        var current: Int?
        var target: Int?
        var usesFahrenheit = false
        var batteryPercent: Int?
        var isCharging = false
        var liquidState: LiquidState?
        var light: Light?

        /// Takes one value in. Anything malformed is ignored, so a short read
        /// never replaces a good value with a made-up one.
        mutating func apply(_ field: Field, _ data: Data) {
            let bytes = [UInt8](data)
            switch field {
            case .name:
                let text = String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                name = text.isEmpty ? nil : text
            case .currentTemperature:
                if let value = EmberMugSupport.hundredths(bytes) { current = value }
            case .targetTemperature:
                if let value = EmberMugSupport.hundredths(bytes) { target = value }
            case .temperatureUnit:
                if let first = bytes.first { usesFahrenheit = first == 1 }
            case .battery:
                guard bytes.count >= 2, bytes[0] <= 100 else { return }
                batteryPercent = Int(bytes[0])
                isCharging = bytes[1] == 1
            case .liquidState:
                guard let first = bytes.first else { return }
                liquidState = LiquidState(rawValue: first)
            case .light:
                guard bytes.count >= 4 else { return }
                light = Light(red: bytes[0], green: bytes[1], blue: bytes[2], alpha: bytes[3])
            case .pushEvent:
                return
            }
        }

        var isKeepingWarm: Bool { (target ?? 0) > 0 }
    }

    private static func hundredths(_ bytes: [UInt8]) -> Int? {
        guard bytes.count >= 2 else { return nil }
        return Int(bytes[0]) | Int(bytes[1]) << 8
    }

    /// What to read again after an event from the mug.
    static func fieldsToRefresh(afterEvent data: Data) -> [Field] {
        switch data.first {
        case 1, 2, 3: return [.battery]
        case 4: return [.targetTemperature]
        case 5: return [.currentTemperature]
        // The liquid sensor changing is what moves the state.
        case 7, 8: return [.liquidState]
        default: return []
        }
    }

    // MARK: Writes

    static func targetData(_ hundredths: Int) -> Data {
        let value = UInt16(clamping: hundredths)
        return Data([UInt8(value & 0xFF), UInt8(value >> 8)])
    }

    static func unitData(fahrenheit: Bool) -> Data { Data([fahrenheit ? 1 : 0]) }

    static func lightData(_ light: Light) -> Data {
        Data([light.red, light.green, light.blue, light.alpha])
    }

    /// Changes on their way to the mug. Only the newest value of a field
    /// matters: a slider dragged across its range sends where it ended up,
    /// never the whole trail, and one write at a time is in the air.
    struct PendingWrites {
        private var wanted: [Field: Data] = [:]
        private var sent: [Field: Data] = [:]

        var isEmpty: Bool { wanted.isEmpty }

        mutating func want(_ data: Data, for field: Field) { wanted[field] = data }

        /// The value to send now, or nil while one is still unanswered.
        mutating func next(for field: Field) -> Data? {
            guard sent[field] == nil, let data = wanted[field] else { return nil }
            sent[field] = data
            return data
        }

        /// Settles the write in the air and returns what the mug now holds, or
        /// nil when it refused. A refusal also drops whatever was waiting
        /// behind it, since the mug would refuse that too.
        mutating func finish(_ field: Field, accepted: Bool) -> Data? {
            guard let data = sent.removeValue(forKey: field) else { return nil }
            if !accepted || wanted[field] == data { wanted[field] = nil }
            return accepted ? data : nil
        }

        /// The reading with the wanted changes already in place, which is what
        /// the controls show so they never jump back under the pointer.
        func shown(over reading: Reading) -> Reading {
            wanted.reduce(into: reading) { $0.apply($1.key, $1.value) }
        }
    }

    // MARK: Temperatures

    static let defaultTarget = 5700

    /// The range the mug accepts, in the unit on show.
    static func targetRange(fahrenheit: Bool) -> ClosedRange<Double> {
        fahrenheit ? 120...145 : 49...63
    }

    static func targetStep(fahrenheit: Bool) -> Double { fahrenheit ? 1 : 0.5 }

    static func degrees(_ hundredths: Int, fahrenheit: Bool) -> Double {
        let celsius = Double(hundredths) / 100
        return fahrenheit ? celsius * 9 / 5 + 32 : celsius
    }

    /// Degrees picked on a control, held to the accepted range and the step.
    static func hundredths(_ degrees: Double, fahrenheit: Bool) -> Int {
        let range = targetRange(fahrenheit: fahrenheit)
        let step = targetStep(fahrenheit: fahrenheit)
        let picked = min(max((degrees / step).rounded() * step, range.lowerBound), range.upperBound)
        let celsius = fahrenheit ? (picked - 32) * 5 / 9 : picked
        return Int((celsius * 100).rounded())
    }

    static func text(_ hundredths: Int, fahrenheit: Bool, locale: Locale = .current) -> String {
        let value = degrees(hundredths, fahrenheit: fahrenheit)
        let digits = value.formatted(.number.precision(.fractionLength(fahrenheit ? 0 : 1)).locale(locale))
        return digits + (fahrenheit ? "°F" : "°C")
    }

    // MARK: Finding and keeping the mug

    /// Whether an advertisement is an Ember mug's. A mug that is not in
    /// pairing mode can leave its service out, so its maker or its factory
    /// name are enough.
    static func isMug(name: String?, services: [String], manufacturerData: Data?) -> Bool {
        if services.contains(where: { service in
            serviceUUIDs.contains { $0.caseInsensitiveCompare(service) == .orderedSame }
        }) { return true }
        if let bytes = manufacturerData.map([UInt8].init), bytes.count >= 2,
           Int(bytes[0]) | Int(bytes[1]) << 8 == manufacturerID { return true }
        return name == "Ember" || name?.hasPrefix("Ember ") == true
    }

    /// How long to wait before asking for a dropped mug again. The request
    /// itself waits in the Bluetooth controller at no cost; the pause only
    /// keeps a mug that connects and drops at once from spinning.
    static func reconnectDelay(attempt: Int) -> TimeInterval {
        min(60, pow(2, Double(min(max(attempt, 1), 6))))
    }
}
