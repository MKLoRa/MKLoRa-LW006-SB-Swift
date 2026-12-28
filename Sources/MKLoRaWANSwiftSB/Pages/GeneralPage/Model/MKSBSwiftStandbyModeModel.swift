//
//  MKSBSwiftStandbyModeModel.swift
//  MKLoRaWANSwiftSB
//
//  待机模式数据源（对应 OC `MKSBStandbyModeModel`）
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKSBSwiftStandbyModeModel: NSObject, MKLoRaSwiftStandbyModePageProtocol {

    public var strategy: Int = 0

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    let readQueue = DispatchQueue(label: "StandbyModeQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readStrategy() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readStandbyModePositioningStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = MKSBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configStrategy() -> Bool {
        var success = false
        let strategy = MKSBSwiftPositioningStrategy(rawValue: self.strategy) ?? .wifi
        MKSBSwiftInterface.sb_configStandbyModePositioningStrategy(strategy, sucBlock: {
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
            let error = NSError(domain: "StandbyModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
