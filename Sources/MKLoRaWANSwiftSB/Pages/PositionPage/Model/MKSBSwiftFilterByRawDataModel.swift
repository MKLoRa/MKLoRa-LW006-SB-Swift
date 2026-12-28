//
//  MKSBSwiftFilterByRawDataModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by Raw Data 页数据模型（对应 OC `MKSBFilterByRawDataModel`）
public class MKSBSwiftFilterByRawDataModel: NSObject, MKLoRaSwiftFilterByRawDataPageProtocol {

    public var pageTitle: String? = "Filter by Raw Data"

    public var iBeacon: Bool = false

    public var uid: Bool = false

    public var url: Bool = false

    public var tlm: Bool = false

    public var bxpBeacon: Bool = false

    public var bxpDeviceInfo: Bool = false

    public var bxpAcc: Bool = false

    public var bxpTH: Bool = false

    public var bxpButton: Bool = false

    public var bxpTag: Bool = false

    public var pir: Bool = false

    public var tof: Bool = false

    public var nanoBeacon: Bool = false

    public var other: Bool = false

    private let readQueue = DispatchQueue(label: "FilterByRawDataQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    /// SB 硬件 section2 只支持 4 种
    public func supportedRawDataTypesForSection2() -> [MKLoRaSwiftFilterByRawDataType] {
        [.bxpButton, .bxpTag, .pir, .other]
    }

    /// section2 点击 push 对应子 Controller
    public func pushFilterController(forRawType rawType: MKLoRaSwiftFilterByRawDataType,
                                     navController: UINavigationController?) {
        switch rawType {
        case .bxpButton:
            let vc = MKLoRaSwiftFilterByBXPButtonController()
            let model = MKSBSwiftFilterByBXPButtonModel()
            model.pageTitle = "BXP-Button Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpTag:
            let vc = MKLoRaSwiftFilterByBXPTagController()
            let model = MKSBSwiftFilterByBXPTagModel()
            model.pageTitle = "BXP-T&S"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .pir:
            let vc = MKLoRaSwiftFilterByPirController()
            let model = MKSBSwiftFilterByPirModel()
            model.pageTitle = "MK-PIR Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .other:
            let vc = MKLoRaSwiftFilterByOtherController()
            let model = MKSBSwiftFilterByOtherModel()
            model.pageTitle = "Other Type Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        default:
            return
        }
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterByRawDataStatus() {
                self.operationFailedBlock(with: "Read Data Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 配置 BXP-Device Info 过滤开关
    public func configBXPDeviceInfoStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftInterface.sb_configFilterByBXPDeviceInfoStatus(isOn, sucBlock: {
            self.bxpDeviceInfo = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// 配置 BXP-ACC 过滤开关
    public func configBXPAccStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftInterface.sb_configBXPAccFilterStatus(isOn, sucBlock: {
            self.bxpAcc = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// 配置 BXP-T&H 过滤开关
    public func configBXPTHStatus(_ isOn: Bool,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftInterface.sb_configBXPTHFilterStatus(isOn, sucBlock: {
            self.bxpTH = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - Private method

    private func readFilterByRawDataStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterTypeStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.iBeacon = MKSBSwiftValue.bool(result?["iBeacon"])
            self.uid = MKSBSwiftValue.bool(result?["uid"])
            self.url = MKSBSwiftValue.bool(result?["url"])
            self.tlm = MKSBSwiftValue.bool(result?["tlm"])
            self.bxpBeacon = MKSBSwiftValue.bool(result?["bxp_beacon"])
            self.bxpDeviceInfo = MKSBSwiftValue.bool(result?["bxp_deviceInfo"])
            self.bxpAcc = MKSBSwiftValue.bool(result?["bxp_acc"])
            self.bxpTH = MKSBSwiftValue.bool(result?["bxp_th"])
            self.bxpButton = MKSBSwiftValue.bool(result?["bxp_button"])
            self.bxpTag = MKSBSwiftValue.bool(result?["bxp_tag"])
            self.pir = MKSBSwiftValue.bool(result?["pir"])
            self.other = MKSBSwiftValue.bool(result?["other"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "FilterByRawDataParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
