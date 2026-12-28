//
//  MKSBSwiftModuleRouter.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANSB_Module`）
@MainActor
public enum MKSBSwiftModuleRouter {

    /// 扫描页面
    public static func scanController() -> UIViewController {
        MKSBSwiftScanController()
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKSBSwiftAboutModel()
        return vc
    }
}
