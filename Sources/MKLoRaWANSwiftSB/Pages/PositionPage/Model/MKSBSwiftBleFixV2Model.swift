//
//  MKSBSwiftBleFixV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）Bluetooth Fix 数据源
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule

/// Bluetooth Fix 页数据模型（V2 协议，对应 OC `MKSBBleFixV2Model`）
public class MKSBSwiftBleFixV2Model: MKSBSwiftBleFixDataModel {

    private let v2ReadQueue = DispatchQueue(label: "BleFixV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - 核心

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readBlePositioningTimeout() {
                self.operationFailedBlock(with: "Read Timeout Error", block: failedBlock)
                return
            }

            if !self.readBlePositioningMac() {
                self.operationFailedBlock(with: "Read Number Error", block: failedBlock)
                return
            }

            if !self.readBlePriority() {
                self.operationFailedBlock(with: "Read Ble Priority Error", block: failedBlock)
                return
            }

            if !self.readFilterRssi() {
                self.operationFailedBlock(with: "Read Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.readPHYMode() {
                self.operationFailedBlock(with: "Read PHY Mode Error", block: failedBlock)
                return
            }

            if !self.readFilterRelationship() {
                self.operationFailedBlock(with: "Read Filter Relationship Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configBlePositioningTimeout() {
                self.operationFailedBlock(with: "Config Timeout Error", block: failedBlock)
                return
            }

            if !self.configBlePositioningMac() {
                self.operationFailedBlock(with: "Config Number Error", block: failedBlock)
                return
            }

            if !self.configBlePriority() {
                self.operationFailedBlock(with: "Config Ble Priority Error", block: failedBlock)
                return
            }

            if !self.configFilterRssi() {
                self.operationFailedBlock(with: "Config Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.configPHYMode() {
                self.operationFailedBlock(with: "Config PHY Mode Error", block: failedBlock)
                return
            }

            if !self.configFilterRelationship() {
                self.operationFailedBlock(with: "Config Filter Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    override func readBlePositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0821", taskID: .v2ReadBlePositioningTimeout, sucBlock: { returnData in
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

    override func configBlePositioningTimeout() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(timeout)), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0821", data: value, taskID: .v2ConfigBlePositioningTimeout, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readBlePositioningMac() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0822", taskID: .v2ReadBlePositioningNumberOfMac, sucBlock: { returnData in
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

    override func configBlePositioningMac() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(number)), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0822", data: value, taskID: .v2ConfigBlePositioningNumberOfMac, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readBlePriority() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0820", taskID: .v2ReadBluetoothFixMechanism, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.priority = MKSBSwiftValue.int(result?["priority"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configBlePriority() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(priority), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0820", data: value, taskID: .v2ConfigBluetoothFixMechanism, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readFilterRssi() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0401", taskID: .v2ReadRssiFilterValue, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.rssi = MKSBSwiftValue.int(result?["rssi"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configFilterRssi() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0401", data: value, taskID: .v2ConfigRssiFilterValue, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPHYMode() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0400", taskID: .v2ReadScanningPHYType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.phy = MKSBSwiftValue.int(result?["phyType"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configPHYMode() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(phy), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0400", data: value, taskID: .v2ConfigScanningPHYType, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readFilterRelationship() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0402", taskID: .v2ReadFilterRelationship, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.relationship = MKSBSwiftValue.int(result?["relationship"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configFilterRelationship() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0402", data: value, taskID: .v2ConfigFilterRelationship, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }
}
