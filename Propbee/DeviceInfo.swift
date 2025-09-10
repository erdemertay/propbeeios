//
//  DeviceInfo.swift
//  Propbee
//
//  Created by Cascade on 10.09.2025.
//

import Foundation
import UIKit

struct DeviceInfo {
    let deviceId: String
    let model: String
    let systemName: String
    let systemVersion: String
    let appVersion: String
    let appBuild: String
    let locale: String
    let languageCode: String
    let regionCode: String
    let isSimulator: Bool
    let deviceType: String // iPhone/iPad/etc.

    static func current() -> DeviceInfo {
        let device = UIDevice.current
        let id = device.identifierForVendor?.uuidString ?? "unknown"
        let model = DeviceInfo.hardwareModel()
        let systemName = device.systemName
        let systemVersion = device.systemVersion

        let bundle = Bundle.main
        let appVersion = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "unknown"
        let appBuild = bundle.object(forInfoDictionaryKey: kCFBundleVersionKey as String) as? String ?? "unknown"

        let locale = Locale.current.identifier
        let languageCode = Locale.current.languageCode ?? "unknown"
        let regionCode = Locale.current.regionCode ?? "unknown"

        #if targetEnvironment(simulator)
        let isSimulator = true
        #else
        let isSimulator = false
        #endif

        let deviceType = device.userInterfaceIdiom == .pad ? "iPad" : (device.userInterfaceIdiom == .phone ? "iPhone" : "unknown")

        return DeviceInfo(
            deviceId: id,
            model: model,
            systemName: systemName,
            systemVersion: systemVersion,
            appVersion: appVersion,
            appBuild: appBuild,
            locale: locale,
            languageCode: languageCode,
            regionCode: regionCode,
            isSimulator: isSimulator,
            deviceType: deviceType
        )
    }

    // Returns a hardware identifier like "iPhone15,3" when possible
    private static func hardwareModel() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce(into: "") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            identifier.append(String(UnicodeScalar(UInt8(value))))
        }
        return identifier.isEmpty ? UIDevice.current.model : identifier
    }
}
