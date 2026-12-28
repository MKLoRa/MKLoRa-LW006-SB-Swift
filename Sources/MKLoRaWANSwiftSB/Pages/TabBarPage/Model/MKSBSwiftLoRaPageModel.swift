//
//  MKSBSwiftLoRaPageModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRa 页面数据模型（对应 OC `MKSBLoRaPageModel`）
public class MKSBSwiftLoRaPageModel: MKLoRaSwiftPageProtocol {

    public var modem = ""

    public var region = ""

    public var classType = ""

    /// 网络连接状态
    public var networkStatus = ""

    private let readQueue = DispatchQueue(label: "LoRaQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlockWithMsg("Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readClassType() {
                self.operationFailedBlockWithMsg("Read Class Type Error", block: failedBlock)
                return
            }
            if !self.readNetworkStatus() {
                self.operationFailedBlockWithMsg("Read Network Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func loraPagePushToLoRaSetting(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let pageProtocol: MKLoRaSwiftFullSettingPageProtocol
            if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
                pageProtocol = MKSBSwiftLoRaSettingV2Model()
            } else {
                pageProtocol = MKSBSwiftLoRaSettingModel()
            }
            // 对应 OC 的 MKLoRaFullSettingController（LoRa Setting 页）
            let vc = MKLoRaSwiftFullSettingController(pageProtocol: pageProtocol)
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPagePushToLoRaApplication(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftApplicationController()
            if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
                vc.pageProtocol = MKSBSwiftLoRaAppSettingV2Model()
            } else {
                vc.pageProtocol = MKSBSwiftLoRaAppSettingModel()
            }
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPageHandleLeftButtonTap(from controller: UIViewController) -> Bool {
        NotificationCenter.default.post(name: .mk_sb_popToRootViewControllerNotification, object: nil)
        return true
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            // V2 协议：1:ABP，2:OTAA
            MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0502", taskID: .v2ReadLorawanModem, sucBlock: { returnData in
                success = true
                let result = returnData["result"] as? [String: Any]
                self.modem = (MKSBSwiftValue.int(result?["modem"]) == 1) ? "ABP" : "OTAA"
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
            _ = semaphore.wait(timeout: .distantFuture)
            return success
        }
        MKSBSwiftInterface.sb_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.modem = (MKSBSwiftValue.int(result?["modem"]) == 1) ? "ABP" : "OTAA"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0501", taskID: .v2ReadLorawanRegion, sucBlock: { returnData in
                success = true
                let result = returnData["result"] as? [String: Any]
                let regionDic = self.regionDic()
                self.region = regionDic[MKSBSwiftValue.string(result?["region"])] ?? ""
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
            _ = semaphore.wait(timeout: .distantFuture)
            return success
        }
        MKSBSwiftInterface.sb_readLorawanRegion(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let regionDic = self.regionDic()
            self.region = regionDic[MKSBSwiftValue.string(result?["region"])] ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readClassType() -> Bool {
        classType = "ClassA"
        return true
    }

    private func readNetworkStatus() -> Bool {
        var success = false
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0500", taskID: .v2ReadLorawanNetworkStatus, sucBlock: { returnData in
                success = true
                let result = returnData["result"] as? [String: Any]
                let type = MKSBSwiftValue.int(result?["status"])
                if type == 0 {
                    self.networkStatus = "Connecting"
                } else {
                    self.networkStatus = "Connected"
                }
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
            _ = semaphore.wait(timeout: .distantFuture)
            return success
        }
        MKSBSwiftInterface.sb_readLorawanNetworkStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let type = MKSBSwiftValue.int(result?["status"])
            if type == 0 {
                self.networkStatus = "Connecting"
            } else {
                self.networkStatus = "Connected"
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func regionDic() -> [String: String] {
        [
            "0": "AS923",
            "1": "AU915",
            "2": "CN470",
            "3": "CN779",
            "4": "EU433",
            "5": "EU868",
            "6": "KR920",
            "7": "IN865",
            "8": "US915",
            "9": "RU864",
            "10": "AS923-1",
            "11": "AS923-2",
            "12": "AS923-3",
            "13": "AS923-4",
        ]
    }
}
