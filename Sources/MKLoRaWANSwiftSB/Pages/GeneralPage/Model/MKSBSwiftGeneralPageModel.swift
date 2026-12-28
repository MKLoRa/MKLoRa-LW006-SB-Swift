//
//  MKSBSwiftGeneralPageModel.swift
//  MKLoRaWANSwiftSB
//
//  General Settings 页数据模型（对应 OC `MKSBGeneralPageModel`）
//

import Foundation

import MKBaseSwiftModule

public class MKSBSwiftGeneralPageModel: NSObject {

    /// Heartbeat Interval
    public var interval: String = ""

    let readQueue = DispatchQueue(label: "GeneralSettingsQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readInterval() {
                self.operationFailedBlock(with: "Read Interval Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configInterval() {
                self.operationFailedBlock(with: "Config Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readHeartbeatInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configHeartbeatInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "GeneralSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        guard MKValid.isStringValid(interval), let value = Int(interval) else {
            return false
        }
        return value >= 1 && value <= 14400
    }
}
