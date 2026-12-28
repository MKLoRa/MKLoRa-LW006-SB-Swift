//
//  MKSBSwiftOutdoorFixV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）Outdoor Fix 数据源
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// Outdoor Fix 页数据模型（V2 协议，对应 OC `MKSBOutdoorFixV2Model`）
public class MKSBSwiftOutdoorFixV2Model: MKSBSwiftOutdoorFixModel {

    private let v2ReadQueue = DispatchQueue(label: "outdoorFixV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readOutdoorBLEReportInterval() {
                self.operationFailedBlock(with: "Read Outdoor BLE Report Interval Error", block: failedBlock)
                return
            }

            if !self.readOutdoorGPSReportInterval() {
                self.operationFailedBlock(with: "Read Outdoor GPS Report Interval Error", block: failedBlock)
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

            if !self.configOutdoorBLEReportInterval() {
                self.operationFailedBlock(with: "Config Outdoor BLE Report Interval Error", block: failedBlock)
                return
            }

            if !self.configOutdoorGPSReportInterval() {
                self.operationFailedBlock(with: "Config Outdoor GPS Report Interval Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    override func readOutdoorBLEReportInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0808", taskID: .v2ReadOutdoorBLEReportInterval, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.bleInterval = MKSBSwiftValue.string(result?["interval"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configOutdoorBLEReportInterval() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(bleInterval)), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0808", data: value, taskID: .v2ConfigOutdoorBLEReportInterval, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readOutdoorGPSReportInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0809", taskID: .v2ReadOutdoorGPSReportInterval, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.gpsInterval = MKSBSwiftValue.string(result?["interval"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configOutdoorGPSReportInterval() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(gpsInterval)), byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0809", data: value, taskID: .v2ConfigOutdoorGPSReportInterval, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }
}
