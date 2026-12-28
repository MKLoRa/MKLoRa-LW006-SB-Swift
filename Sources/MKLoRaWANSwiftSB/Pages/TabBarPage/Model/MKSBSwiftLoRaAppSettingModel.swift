//
//  MKSBSwiftLoRaAppSettingModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Application Settings 页面数据模型（对应 OC `MKSBLoRaAppSettingModel`）
public class MKSBSwiftLoRaAppSettingModel: MKLoRaSwiftApplicationPageProtocol {

    public var timeSyncInterval = ""

    public var checkInterval = ""

    let readQueue = DispatchQueue(label: "LoRaAppSettingQueue")

    let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftApplicationPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Read Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.readNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Read Network Check Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Config Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.configNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Config Network Check Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func pushToMessageTypePage(from controller: UIViewController) {
        MainActor.assumeIsolated {
            let vc = MKSBSwiftMessageTypeController()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
    }

    // MARK: - interface

    func readTimeSyncInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLorawanTimeSyncInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeSyncInterval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configTimeSyncInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configTimeSyncInterval(Int(timeSyncInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readNetworkCheckInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLorawanNetworkCheckInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.checkInterval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configNetworkCheckInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLorawanNetworkCheckInterval(Int(checkInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "LoRaAppSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        if !MKValid.isStringValid(timeSyncInterval)
            || (Int(timeSyncInterval) ?? 0) < 0
            || (Int(timeSyncInterval) ?? 0) > 255 {
            return false
        }
        if !MKValid.isStringValid(checkInterval)
            || (Int(checkInterval) ?? 0) < 0
            || (Int(checkInterval) ?? 0) > 255 {
            return false
        }
        return true
    }
}
