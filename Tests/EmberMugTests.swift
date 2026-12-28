// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

enum EmberMugTests {
    typealias Support = EmberMugSupport

    static func run(_ suite: TestSuite) {
        catalog(suite)
        readings(suite)
        writes(suite)
        temperatures(suite)
        discovery(suite)
    }

    private static func catalog(_ suite: TestSuite) {
        suite.expect(!AppFeature.emberMug.installedByDefault && AppFeature.emberMug.group == .tools,
                     "the Ember mug is a tool nobody gets without asking")
        suite.expect(AppFeature.emberMug.settingsDestination
                        == FeatureSettingsDestination(.quickTools, sectionAnchor: .emberMug)
                        && AppFeature.emberMug.settingsDestination.hasValidSectionAnchor
                        && FeatureVisibilitySupport.features(for: .quickTools).contains(.emberMug),
                     "the Ember mug owns a section of Quick tools and can keep the page alive alone")
        let backup = SettingsBackupSupport.exportKeys()
        suite.expect(!backup.contains(DefaultsKey.emberMugIdentifier)
                        && backup.contains(DefaultsKey.emberMugTarget)
                        && backup.contains(DefaultsKey.panelShowEmberMug),
                     "a backup carries the mug's settings but not this Mac's identifier for it")
    }

    private static func readings(_ suite: TestSuite) {
        var reading = Support.Reading()
        reading.apply(.currentTemperature, Data([0xAE, 0x15]))
        reading.apply(.targetTemperature, Data([0x7C, 0x15]))
        reading.apply(.battery, Data([0x4F, 0x01, 0x1C, 0x0C, 0x00]))
        reading.apply(.liquidState, Data([5]))
        reading.apply(.temperatureUnit, Data([1]))
        reading.apply(.name, Data("Desk\0\0".utf8))
        reading.apply(.light, Data([0xBF, 0xFF, 0x00, 0x80]))
        suite.expect(reading.current == 5550 && reading.target == 5500, "temperatures are little endian hundredths")
        suite.expect(reading.batteryPercent == 79 && reading.isCharging, "battery carries its charge and the coaster")
        suite.expect(reading.liquidState == .heating && reading.usesFahrenheit && reading.name == "Desk",
                     "state, unit and name are decoded")
        suite.expect(reading.light == Support.Light(red: 0xBF, green: 0xFF, blue: 0, alpha: 0x80),
                     "the light is red, green, blue, brightness")

        let before = reading
        reading.apply(.currentTemperature, Data([0x01]))
        reading.apply(.battery, Data([0xFF, 0x00]))
        reading.apply(.light, Data([1, 2]))
        suite.expect(reading == before, "a malformed value never replaces a good one")

        // CoreBluetooth may hand over a slice whose indices do not start at 0.
        var sliced = Support.Reading()
        sliced.apply(.targetTemperature, Data([9, 9, 0x7C, 0x15]).dropFirst(2))
        suite.expect(sliced.target == 5500, "a data slice decodes like any other data")

        suite.expect(Support.fieldsToRefresh(afterEvent: Data([2])) == [.battery]
                        && Support.fieldsToRefresh(afterEvent: Data([8])) == [.liquidState]
                        && Support.fieldsToRefresh(afterEvent: Data([6])).isEmpty
                        && Support.fieldsToRefresh(afterEvent: Data()).isEmpty,
                     "an event refreshes only what it is about")
    }

    private static func writes(_ suite: TestSuite) {
        suite.expect(Support.targetData(5550) == Data([0xAE, 0x15]) && Support.targetData(0) == Data([0, 0]),
                     "a target is written the way it is read, and zero turns heating off")

        var reading = Support.Reading()
        reading.target = 5000
        var writes = Support.PendingWrites()
        writes.want(Support.targetData(5100), for: .targetTemperature)
        suite.expect(writes.next(for: .targetTemperature) == Support.targetData(5100), "a change is sent")
        writes.want(Support.targetData(5200), for: .targetTemperature)
        writes.want(Support.targetData(5300), for: .targetTemperature)
        suite.expect(writes.next(for: .targetTemperature) == nil, "nothing is sent while a write is unanswered")
        suite.expect(writes.shown(over: reading).target == 5300, "the controls show the newest choice")
        suite.expect(writes.finish(.targetTemperature, accepted: true) == Support.targetData(5100)
                        && writes.next(for: .targetTemperature) == Support.targetData(5300),
                     "only the newest of the waiting values follows")
        suite.expect(writes.finish(.targetTemperature, accepted: false) == nil && writes.isEmpty
                        && writes.shown(over: reading).target == 5000,
                     "a refused change gives way to what the mug really holds")
    }

    private static func temperatures(_ suite: TestSuite) {
        let us = Locale(identifier: "en_US")
        suite.expect(Support.text(5550, fahrenheit: false, locale: us) == "55.5°C"
                        && Support.text(5550, fahrenheit: true, locale: us) == "132°F",
                     "temperatures read in the mug's unit")
        suite.expect(Support.hundredths(20, fahrenheit: false) == 4900
                        && Support.hundredths(200, fahrenheit: true) == 6278,
                     "a target never leaves the range the mug accepts")
        suite.expect((120...145).allSatisfy {
            let stored = Support.hundredths(Double($0), fahrenheit: true)
            return Int(Support.degrees(stored, fahrenheit: true).rounded()) == $0
        }, "every whole Fahrenheit degree survives the trip through the mug")
    }

    private static func discovery(_ suite: TestSuite) {
        suite.expect(Support.Field.targetTemperature.uuidString == "FC540003-236C-4C94-8FA9-944A3E5353FA"
                        && Support.Field(uuidString: "fc540014-236c-4c94-8fa9-944a3e5353fa") == .light
                        && Support.Field(uuidString: "2A19") == nil,
                     "characteristics are matched by identifier, whatever its case")
        suite.expect(Support.isMug(name: nil, services: ["fc543622-236c-4c94-8fa9-944a3e5353fa"], manufacturerData: nil)
                        && Support.isMug(name: "Kitchen", services: [], manufacturerData: Data([0xC1, 0x03, 0x01]))
                        && Support.isMug(name: "Ember Ceramic Mug", services: [], manufacturerData: nil),
                     "a mug is known by its service, its maker or its factory name")
        suite.expect(!Support.isMug(name: "Embertone Speaker", services: ["180F"], manufacturerData: Data([0x4C, 0x00]))
                        && !Support.isMug(name: nil, services: [], manufacturerData: Data([0xC1])),
                     "other accessories are left out")
        suite.expect(Support.reconnectDelay(attempt: 1) == 2 && Support.reconnectDelay(attempt: 50) == 60,
                     "a mug that keeps dropping is asked for ever more slowly")
    }
}
