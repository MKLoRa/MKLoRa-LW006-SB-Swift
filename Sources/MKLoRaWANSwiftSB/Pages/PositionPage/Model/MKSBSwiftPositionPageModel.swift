//
//  MKSBSwiftPositionPageModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation

/// Positioning Strategy 页数据模型（对应 OC `MKSBPositionPageModel`）
public class MKSBSwiftPositionPageModel: NSObject {

    /// Offline Fix
    public var offline: Bool = false

    private let readQueue = DispatchQueue(label: "PositioningStrategyQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readOfflineFix() {
                self.operationFailedBlock(with: "Read Offline Fix Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configOffline(_ offline: Bool,
                              sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configOfflineFix(offline) {
                self.operationFailedBlock(with: "Config Offline Fix Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface（子类覆写）

    func readOfflineFix() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readOfflineFixStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.offline = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configOfflineFix(_ offline: Bool) -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configOfflineFix(offline, sucBlock: {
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
            let error = NSError(domain: "PositioningStrategy",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
