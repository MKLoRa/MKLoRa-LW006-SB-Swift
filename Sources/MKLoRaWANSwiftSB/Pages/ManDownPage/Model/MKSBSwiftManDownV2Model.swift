//
//  MKSBSwiftManDownV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）ManDown 检测数据源
//  对应 OC `MKSBManDownV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule

public class MKSBSwiftManDownV2Model: MKSBSwiftManDownModel {

    private let v2ReadQueue = DispatchQueue(label: "manDownV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readManDownStatus() {
                self.operationFailed(with: "Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readV2Strategy() {
                self.operationFailed(with: "Read Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.readTimeout() {
                self.operationFailed(with: "Read Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailed(with: "Read Detection Interval Error", block: failedBlock)
                return
            }
            if !self.readStartEvent() {
                self.operationFailed(with: "Read Start Event Error", block: failedBlock)
                return
            }
            if !self.readEndEvent() {
                self.operationFailed(with: "Read End Event Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public override func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.validParams() {
                self.operationFailed(with: "Opps！Save failed. Please check the input characters and try again.",
                                     block: failedBlock)
                return
            }
            if !self.configManDownStatus() {
                self.operationFailed(with: "Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configV2Strategy() {
                self.operationFailed(with: "Config Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.configTimeout() {
                self.operationFailed(with: "Config Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailed(with: "Config Detection Interval Error", block: failedBlock)
                return
            }
            if !self.configStartEvent() {
                self.operationFailed(with: "Config Start Event Error", block: failedBlock)
                return
            }
            if !self.configEndEvent() {
                self.operationFailed(with: "Config End Event Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readManDownStatus() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0670", taskID: .v2ReadManDownStatus, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.detection = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configManDownStatus() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0670", data: (detection ? "01" : "00"),
                                                     taskID: .v2ConfigManDownStatus, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readV2Strategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0672", taskID: .v2ReadManDownPosStrategy, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = MKSBSwiftValue.int(result?["strategy"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configV2Strategy() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0672", data: value,
                                                     taskID: .v2ConfigManDownPosStrategy, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0671", taskID: .v2ReadManDownTimeout, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKSBSwiftValue.string(result?["timeout"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeout() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(timeout) ?? 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0671", data: value,
                                                     taskID: .v2ConfigManDownTimeout, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0673", taskID: .v2ReadManDownReportInterval, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKSBSwiftValue.string(result?["interval"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(interval) ?? 0), byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0673", data: value,
                                                     taskID: .v2ConfigManDownReportInterval, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStartEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0674", taskID: .v2ReadManDownStartEvent, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.start = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStartEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0674", data: (start ? "01" : "00"),
                                                     taskID: .v2ConfigManDownStartEvent, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEndEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0675", taskID: .v2ReadManDownEndEvent, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.end = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEndEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0675", data: (end ? "01" : "00"),
                                                     taskID: .v2ConfigManDownEndEvent, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailed(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "manDownParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || (Int(timeout) ?? 0) < 1 || (Int(timeout) ?? 0) > 120 {
            return false
        }
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 10 || (Int(interval) ?? 0) > 600 {
            return false
        }
        return true
    }
}
