//
//  MKSBSwiftIndicatorSettingsModel.swift
//  MKLoRaWANSwiftSB
//
//  V1 协议指示灯设置数据源（对应 OC `MKSBIndicatorSettingsModel`）
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule

public class MKSBSwiftIndicatorSettingsModel: NSObject, MKSBSwiftIndicatorSettingsProtocol {

    public var deviceState: Bool = false

    public var lowPower: Bool = false

    public var charging: Bool = false

    public var fullCharge: Bool = false

    public var bluetoothConnection: Bool = false

    public var networkCheck: Bool = false

    public var inFix: Bool = false

    public var fixSuccessful: Bool = false

    public var failToFix: Bool = false

    private let readQueue = DispatchQueue(label: "indicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let settings = result?["indicatorSettings"] as? [String: Any]
            self.deviceState = MKSBSwiftValue.bool(settings?["deviceState"])
            self.lowPower = MKSBSwiftValue.bool(settings?["lowPower"])
            self.charging = MKSBSwiftValue.bool(settings?["charging"])
            self.fullCharge = MKSBSwiftValue.bool(settings?["fullCharge"])
            self.bluetoothConnection = MKSBSwiftValue.bool(settings?["bluetoothConnection"])
            self.networkCheck = MKSBSwiftValue.bool(settings?["networkCheck"])
            self.inFix = MKSBSwiftValue.bool(settings?["inFix"])
            self.fixSuccessful = MKSBSwiftValue.bool(settings?["fixSuccessful"])
            self.failToFix = MKSBSwiftValue.bool(settings?["failToFix"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configIndicatorSettings(self, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "indicatorSettingsParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
