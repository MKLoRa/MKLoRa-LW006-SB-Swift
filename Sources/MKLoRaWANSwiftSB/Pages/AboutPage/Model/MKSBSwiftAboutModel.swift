//
//  MKSBSwiftAboutModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKSBAboutModel`）
public class MKSBSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW006"
        // 与 OC 一致：App 版本号写死在模型里
        appVersionLabel = "APP Version:1.0.5"
        firmwareLabel = "FW Version:V1.0"
    }

    public var aboutIcon: UIImage? {
        MKSBSwiftResource.icon(name: "sb_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKSBSwiftResource.icon(name: "sb_aboutBottomIcon")
    }
}
