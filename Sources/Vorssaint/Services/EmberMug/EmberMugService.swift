// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import CoreBluetooth

/// Keeps one Ember mug connected and passes changes to it. Main thread only;
/// the Bluetooth manager delivers there too.
///
/// Nothing touches Bluetooth, and macOS asks for no permission, until the
/// user looks for a mug or one is already remembered. After that there is no
/// polling: the mug reports its own changes, and a mug out of reach is a
/// single standing request in the Bluetooth controller.
final class EmberMugService: NSObject, ObservableObject {
    static let shared = EmberMugService()

    typealias Support = EmberMugSupport

    enum Phase: Equatable {
        /// No mug chosen, or the chosen one was disconnected by the user.
        case idle
        case searching
        /// The user picked a mug and is waiting for it.
        case connecting
        /// A remembered mug is asleep or out of range.
        case waiting
        case connected
    }

    enum Problem: Equatable {
        case bluetoothOff, notAllowed, unsupported, notFound, connectionFailed, changeRefused
    }

    struct FoundMug: Identifiable, Equatable {
        let id: UUID
        let name: String
    }

    @Published private(set) var phase: Phase = .idle
    @Published private(set) var problem: Problem?
    @Published private(set) var found: [FoundMug] = []
    /// What the controls show: the mug's own values with unsent changes on top.
    @Published private(set) var reading = Support.Reading()
    @Published private(set) var hasRememberedMug: Bool

    private var central: CBCentralManager?
    private var candidates: [UUID: CBPeripheral] = [:]
    private var mug: CBPeripheral?
    private var characteristics: [Support.Field: CBCharacteristic] = [:]
    private var heard = Support.Reading()
    private var writes = Support.PendingWrites()
    private var flushes: [Support.Field: DispatchWorkItem] = [:]
    private var searchRequested = false
    /// The user let the mug go, so a settings sync must not take it back.
    private var isReleased = false
    private var attempts = 0
    private var timeout: DispatchWorkItem?
    private var retry: DispatchWorkItem?

    private static let searchTime: TimeInterval = 20
    /// Long enough to answer the macOS pairing dialog.
    private static let connectionTime: TimeInterval = 45

    private var rememberedID: UUID? {
        get { UserDefaults.standard.string(forKey: DefaultsKey.emberMugIdentifier).flatMap(UUID.init) }
        set {
            UserDefaults.standard.set(newValue?.uuidString ?? "", forKey: DefaultsKey.emberMugIdentifier)
            hasRememberedMug = newValue != nil
        }
    }

    private override init() {
        hasRememberedMug = UUID(uuidString: UserDefaults.standard
            .string(forKey: DefaultsKey.emberMugIdentifier) ?? "") != nil
        super.init()
    }

    func syncWithPreferences() {
        guard AppFeature.emberMug.isAvailable else {
            isReleased = false
            return stop()
        }
        guard central == nil, !isReleased, rememberedID != nil else { return }
        openCentral()
    }

    /// Lets go of the mug and of Bluetooth.
    func stop() {
        release()
        searchRequested = false
        central?.delegate = nil
        central = nil
        candidates = [:]
        publish(\.found, [])
        publish(\.problem, nil)
        publish(\.phase, .idle)
    }

    // MARK: Actions

    func search() {
        problem = nil
        candidates = [:]
        found = []
        searchRequested = true
        isReleased = false
        phase = .searching
        if central == nil { openCentral() } else { bluetoothStateChanged() }
    }

    func cancelSearch() {
        endSearch()
        phase = .idle
    }

    func connect(to id: UUID) {
        guard let peripheral = candidates[id] else { return }
        endSearch()
        problem = nil
        phase = .connecting
        attempts = 0
        open(peripheral)
        after(Self.connectionTime) { [weak self] in self?.connectionFailed() }
    }

    /// Connects the remembered mug again after a disconnect the user asked for.
    func reconnect() {
        isReleased = false
        problem = nil
        attempts = 0
        if central == nil { openCentral() } else { bluetoothStateChanged() }
    }

    /// Frees the mug for another device until the user, or the next launch,
    /// asks for it again.
    func disconnect() {
        isReleased = true
        stop()
    }

    func forget() {
        stop()
        rememberedID = nil
    }

    /// Reads everything again, for a panel that just opened: the mug can drop
    /// an event, and the drink cools in between.
    func refresh() {
        guard phase == .connected, let mug else { return }
        for field in Support.Field.readable { read(field, from: mug) }
    }

    func setTarget(_ hundredths: Int) {
        if hundredths > 0 { UserDefaults.standard.set(hundredths, forKey: DefaultsKey.emberMugTarget) }
        change(.targetTemperature, to: Support.targetData(hundredths), delay: 0.3)
    }

    /// The mug has no switch of its own: a target of zero is off, so the last
    /// one is kept here for when it comes back on.
    func setKeepsWarm(_ on: Bool) {
        if !on, let target = reading.target, target > 0 {
            UserDefaults.standard.set(target, forKey: DefaultsKey.emberMugTarget)
        }
        change(.targetTemperature, to: Support.targetData(on ? restingTarget : 0))
    }

    /// The target on show: the mug's, or the one it would go back to.
    var restingTarget: Int {
        if let target = reading.target, target > 0 { return target }
        let saved = UserDefaults.standard.integer(forKey: DefaultsKey.emberMugTarget)
        return saved > 0 ? saved : Support.defaultTarget
    }

    func setLight(_ light: Support.Light) { change(.light, to: Support.lightData(light)) }

    func setFahrenheit(_ on: Bool) { change(.temperatureUnit, to: Support.unitData(fahrenheit: on)) }

    func openBluetoothPrivacySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Bluetooth")
        else { return }
        NSWorkspace.shared.open(url)
    }

    // MARK: Changes

    private func change(_ field: Support.Field, to data: Data, delay: TimeInterval = 0) {
        guard phase == .connected, characteristics[field] != nil else { return }
        publish(\.problem, nil)
        writes.want(data, for: field)
        publishReading()
        flushes[field]?.cancel()
        guard delay > 0 else { return flush(field) }
        let work = DispatchWorkItem { [weak self] in self?.flush(field) }
        flushes[field] = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    private func flush(_ field: Support.Field) {
        flushes[field] = nil
        guard let mug, let characteristic = characteristics[field],
              let data = writes.next(for: field) else { return }
        if characteristic.properties.contains(.write) {
            mug.writeValue(data, for: characteristic, type: .withResponse)
        } else {
            // Nothing will answer, so the mug's own value is the answer.
            mug.writeValue(data, for: characteristic, type: .withoutResponse)
            _ = writes.finish(field, accepted: true)
            read(field, from: mug)
        }
    }

    private func read(_ field: Support.Field, from peripheral: CBPeripheral) {
        guard let characteristic = characteristics[field],
              characteristic.properties.contains(.read) else { return }
        peripheral.readValue(for: characteristic)
    }

    private func publishReading() { publish(\.reading, writes.shown(over: heard)) }

    /// The panel keeps its views after closing, so an unchanged value must not
    /// wake them.
    private func publish<Value: Equatable>(_ path: ReferenceWritableKeyPath<EmberMugService, Value>,
                                           _ value: Value) {
        if self[keyPath: path] != value { self[keyPath: path] = value }
    }

    // MARK: Connection

    private func openCentral() {
        central = CBCentralManager(delegate: self, queue: .main,
                                   options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }

    private func bluetoothStateChanged() {
        guard let central else { return }
        switch central.state {
        case .poweredOn:
            if [.bluetoothOff, .notAllowed].contains(problem) { problem = nil }
            if searchRequested { startSearch(central) } else { connectRemembered() }
        case .poweredOff: bluetoothUnavailable(.bluetoothOff)
        case .unauthorized: bluetoothUnavailable(.notAllowed)
        case .unsupported: bluetoothUnavailable(.unsupported)
        case .unknown, .resetting: release()
        @unknown default: release()
        }
    }

    private func bluetoothUnavailable(_ reason: Problem) {
        release()
        searchRequested = false
        candidates = [:]
        publish(\.found, [])
        publish(\.phase, .idle)
        publish(\.problem, reason)
    }

    private func startSearch(_ central: CBCentralManager) {
        release()
        // A mug macOS already holds no longer advertises.
        for peripheral in central.retrieveConnectedPeripherals(
            withServices: Support.serviceUUIDs.map(CBUUID.init(string:))) {
            offer(peripheral, name: peripheral.name)
        }
        central.scanForPeripherals(withServices: nil)
        after(Self.searchTime) { [weak self] in
            guard let self else { return }
            self.endSearch()
            if self.found.isEmpty {
                self.problem = .notFound
                self.phase = .idle
            }
        }
    }

    private func endSearch() {
        searchRequested = false
        timeout?.cancel()
        timeout = nil
        if central?.state == .poweredOn { central?.stopScan() }
    }

    private func offer(_ peripheral: CBPeripheral, name: String?) {
        guard candidates[peripheral.identifier] == nil else { return }
        candidates[peripheral.identifier] = peripheral
        found.append(FoundMug(id: peripheral.identifier, name: name ?? "Ember"))
    }

    private func connectRemembered() {
        guard mug == nil, let central, let id = rememberedID else { return }
        guard let peripheral = central.retrievePeripherals(withIdentifiers: [id]).first else {
            // macOS no longer knows it, so it has to be found again.
            rememberedID = nil
            problem = .notFound
            phase = .idle
            return
        }
        publish(\.phase, .waiting)
        open(peripheral)
    }

    private func open(_ peripheral: CBPeripheral) {
        release()
        mug = peripheral
        peripheral.delegate = self
        central?.connect(peripheral)
    }

    /// Drops the current mug and everything heard from it.
    private func release() {
        timeout?.cancel()
        timeout = nil
        retry?.cancel()
        retry = nil
        for flush in flushes.values { flush.cancel() }
        flushes = [:]
        characteristics = [:]
        writes = Support.PendingWrites()
        heard = Support.Reading()
        publishReading()
        guard let mug else { return }
        self.mug = nil
        mug.delegate = nil
        if central?.state == .poweredOn { central?.cancelPeripheralConnection(mug) }
    }

    private func connectionFailed() {
        release()
        if rememberedID != nil, phase != .connecting {
            // Known to work before: keep asking, ever more slowly.
            attempts += 1
            publish(\.phase, .waiting)
            let work = DispatchWorkItem { [weak self] in self?.connectRemembered() }
            retry = work
            DispatchQueue.main.asyncAfter(deadline: .now() + Support.reconnectDelay(attempt: attempts),
                                          execute: work)
        } else {
            phase = .idle
            problem = .connectionFailed
        }
    }

    private func after(_ delay: TimeInterval, _ action: @escaping () -> Void) {
        timeout?.cancel()
        let work = DispatchWorkItem(block: action)
        timeout = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }
}

extension EmberMugService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard central === self.central else { return }
        bluetoothStateChanged()
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi RSSI: NSNumber) {
        guard searchRequested else { return }
        let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? peripheral.name
        let services = (advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] ?? []).map(\.uuidString)
        guard Support.isMug(name: name, services: services,
                            manufacturerData: advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data)
        else { return }
        offer(peripheral, name: name)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        guard peripheral === mug else { return }
        peripheral.discoverServices(Support.serviceUUIDs.map(CBUUID.init(string:)))
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        guard peripheral === mug else { return }
        connectionFailed()
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        guard peripheral === mug else { return }
        connectionFailed()
    }
}

extension EmberMugService: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard peripheral === mug else { return }
        guard error == nil, let services = peripheral.services, !services.isEmpty else {
            return connectionFailed()
        }
        let wanted = Support.Field.allCases.map { CBUUID(string: $0.uuidString) }
        for service in services { peripheral.discoverCharacteristics(wanted, for: service) }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard peripheral === mug else { return }
        for characteristic in service.characteristics ?? [] {
            guard let field = Support.Field(uuidString: characteristic.uuid.uuidString) else { continue }
            characteristics[field] = characteristic
            if field == .pushEvent {
                peripheral.setNotifyValue(true, for: characteristic)
            } else {
                read(field, from: peripheral)
            }
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard peripheral === mug,
              let field = Support.Field(uuidString: characteristic.uuid.uuidString) else { return }
        guard error == nil, let data = characteristic.value else {
            // macOS pairs behind the first read and answers once that is
            // settled, so an error here is a pairing that did not happen.
            if field == .currentTemperature, phase != .connected { connectionFailed() }
            return
        }
        if field == .pushEvent {
            for field in Support.fieldsToRefresh(afterEvent: data) { read(field, from: peripheral) }
            return
        }
        heard.apply(field, data)
        publishReading()
        // A temperature is the proof that the mug talks to this Mac; only
        // then is it worth remembering.
        if phase != .connected, heard.current != nil {
            timeout?.cancel()
            timeout = nil
            attempts = 0
            rememberedID = peripheral.identifier
            publish(\.problem, nil)
            phase = .connected
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        guard peripheral === mug,
              let field = Support.Field(uuidString: characteristic.uuid.uuidString) else { return }
        if let data = writes.finish(field, accepted: error == nil) {
            heard.apply(field, data)
        } else {
            problem = .changeRefused
            read(field, from: peripheral)
        }
        publishReading()
        // A newer value may have been picked meanwhile, unless its own pause
        // is still running.
        if flushes[field] == nil { flush(field) }
    }
}
