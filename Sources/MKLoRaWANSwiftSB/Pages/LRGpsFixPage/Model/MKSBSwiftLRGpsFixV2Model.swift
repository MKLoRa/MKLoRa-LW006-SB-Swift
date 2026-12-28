//
//  MKSBSwiftLRGpsFixV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）GPS Fix（LR1110）数据源
//

import Foundation

import MKBaseSwiftModule
import MKSwiftBleModule

/// GPS Fix（LR1110）页数据模型（V2 协议，对应 OC `MKSBLRGpsFixV2Model`）
public class MKSBSwiftLRGpsFixV2Model: MKSBSwiftLRGpsFixModel {

    private let v2ReadQueue = DispatchQueue(label: "LRGpsFixV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.readStatelliteThreshold() {
                self.operationFailedBlock(with: "Read Statellite Threshold Error", block: failedBlock)
                return
            }

            if !self.readGPSDataType() {
                self.operationFailedBlock(with: "Read GPS Data Type Error", block: failedBlock)
                return
            }

            if !self.readPositioningSystem() {
                self.operationFailedBlock(with: "Read Positioning System Error", block: failedBlock)
                return
            }

            if !self.readAiding() {
                self.operationFailedBlock(with: "Read Autonomous Aiding Error", block: failedBlock)
                return
            }

            if !self.readLatitudeLongitude() {
                self.operationFailedBlock(with: "Read Latitude Longitude Error", block: failedBlock)
                return
            }

            if !self.readEphemeris() {
                self.operationFailedBlock(with: "Read Notify On Ephemeris Error", block: failedBlock)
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

            if !self.configPositioningTimeout() {
                self.operationFailedBlock(with: "Config Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.configStatelliteThreshold() {
                self.operationFailedBlock(with: "Config Statellite Threshold Error", block: failedBlock)
                return
            }

            if !self.configGPSDataType() {
                self.operationFailedBlock(with: "Config GPS Data Type Error", block: failedBlock)
                return
            }

            if !self.configPositioningSystem() {
                self.operationFailedBlock(with: "Config Positioning System Error", block: failedBlock)
                return
            }

            if !self.configAiding() {
                self.operationFailedBlock(with: "Config Autonomous Aiding Error", block: failedBlock)
                return
            }

            if self.aiding {
                if !self.configLatitudeLongitude() {
                    self.operationFailedBlock(with: "Config Latitude Longitude Error", block: failedBlock)
                    return
                }

                if !self.configEphemeris() {
                    self.operationFailedBlock(with: "Config Notify On Ephemeris Error", block: failedBlock)
                    return
                }
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    override func readPositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0861", taskID: .v2ReadLRPositioningTimeout, sucBlock: { returnData in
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
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0861", data: value, taskID: .v2ConfigLRPositioningTimeout, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readStatelliteThreshold() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0862", taskID: .v2ReadLRStatelliteThreshold, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.threshold = MKSBSwiftValue.string(result?["number"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configStatelliteThreshold() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(threshold)), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0862", data: value, taskID: .v2ConfigLRStatelliteThreshold, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readGPSDataType() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0860", taskID: .v2ReadLRGPSDataType, sucBlock: { returnData in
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

    override func configGPSDataType() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataType), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0860", data: value, taskID: .v2ConfigLRGPSDataType, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPositioningSystem() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0863", taskID: .v2ReadLRPositioningSystem, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.postionSystem = MKSBSwiftValue.int(result?["type"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configPositioningSystem() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(postionSystem), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0863", data: value, taskID: .v2ConfigLRPositioningSystem, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readAiding() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0864", taskID: .v2ReadLRAutonomousAiding, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.aiding = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configAiding() -> Bool {
        var success = false
        // 0:辅助定位 1:自动扫描定位
        let value = aiding ? "00" : "01"
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0864", data: value, taskID: .v2ConfigLRAutonomousAiding, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readLatitudeLongitude() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0865", taskID: .v2ReadLRLatitudeLongitude, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.longitude = MKSBSwiftValue.string(result?["longitude"])
            self.latitude = MKSBSwiftValue.string(result?["latitude"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configLatitudeLongitude() -> Bool {
        var success = false
        let latitudeString = String(format: "%08x", UInt32(bitPattern: Int32(MKSBSwiftValue.int(latitude))))
        let longitudeString = String(format: "%08x", UInt32(bitPattern: Int32(MKSBSwiftValue.int(longitude))))
        let value = latitudeString + longitudeString
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0865", data: value, taskID: .v2ConfigLRLatitudeLongitude, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readEphemeris() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0866", taskID: .v2ReadLRNotifyOnEphemerisStatus, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.start = MKSBSwiftValue.bool(result?["start"])
            self.end = MKSBSwiftValue.bool(result?["end"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configEphemeris() -> Bool {
        var success = false
        let value = (start ? "01" : "00") + (end ? "01" : "00")
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0866", data: value, taskID: .v2ConfigLRNotifyOnEphemerisStatus, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }
}
