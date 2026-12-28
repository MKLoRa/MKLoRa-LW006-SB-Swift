//
//  MKSBSwiftWifiFixV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）WIFI Fix 数据源
//

import Foundation

import MKBaseSwiftModule
import MKSwiftBleModule

/// WIFI Fix 页数据模型（V2 协议，对应 OC `MKSBWifiFixV2Model`）
public class MKSBSwiftWifiFixV2Model: MKSBSwiftWifiFixModel {

    private let v2ReadQueue = DispatchQueue(label: "wifiPositionV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public override func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readMechanism() {
                self.operationFailedBlock(with: "Read Mechanism error", block: failedBlock)
                return
            }

            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read positioning timeout error", block: failedBlock)
                return
            }

            if !self.readNumberOfBSSID() {
                self.operationFailedBlock(with: "Read number of BSSID error", block: failedBlock)
                return
            }

            if !self.readDataType() {
                self.operationFailedBlock(with: "Read Data Type error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public override func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configMechanism() {
                self.operationFailedBlock(with: "Config Mechanism error", block: failedBlock)
                return
            }

            if !self.configPositioningTimeout() {
                self.operationFailedBlock(with: "Config positioning timeout error", block: failedBlock)
                return
            }

            if !self.configNumberOfBSSID() {
                self.operationFailedBlock(with: "Config number of BSSID error", block: failedBlock)
                return
            }

            if !self.configDataType() {
                self.operationFailedBlock(with: "Config Data Type error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    override func readMechanism() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0810", taskID: .v2ReadWifiFixMechanism, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.mechanism = MKSBSwiftValue.int(result?["mechanism"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configMechanism() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mechanism), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0810", data: value, taskID: .v2ConfigWifiFixMechanism, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0811", taskID: .v2ReadWifiPositioningTimeout, sucBlock: { returnData in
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

    override func configPositioningTimeout() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(timeout)), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0811", data: value, taskID: .v2ConfigWifiPositioningTimeout, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readNumberOfBSSID() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0812", taskID: .v2ReadWifiNumberOfBSSID, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.number = MKSBSwiftValue.string(result?["number"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configNumberOfBSSID() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(number)), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0812", data: value, taskID: .v2ConfigWifiNumberOfBSSID, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readDataType() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0813", taskID: .v2ReadWifiDataType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.dataType = MKSBSwiftValue.int(result?["dataType"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configDataType() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataType), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0813", data: value, taskID: .v2ConfigWifiDataType, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || MKSBSwiftValue.int(timeout) < 1 || MKSBSwiftValue.int(timeout) > 10 {
            return false
        }
        if !MKValid.isStringValid(number) || MKSBSwiftValue.int(number) < 1 || MKSBSwiftValue.int(number) > 5 {
            return false
        }
        return true
    }
}
