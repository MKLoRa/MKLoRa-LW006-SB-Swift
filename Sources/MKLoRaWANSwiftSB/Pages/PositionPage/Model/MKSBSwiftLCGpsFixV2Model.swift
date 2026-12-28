//
//  MKSBSwiftLCGpsFixV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）GPS Fix（L76K）数据源
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// GPS Fix（L76K）页数据模型（V2 协议，对应 OC `MKSBLCGpsFixV2Model`）
public class MKSBSwiftLCGpsFixV2Model: MKSBSwiftLCGpsFixModel {

    private let v2ReadQueue = DispatchQueue(label: "LCGpsFixV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - page protocol

    public override var pdopRangeText: String {
        "5 ~ 100"
    }

    // MARK: - interface

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.readPDOP() {
                self.operationFailedBlock(with: "Read PDOP Error", block: failedBlock)
                return
            }

            if !self.readExtrmeMode() {
                self.operationFailedBlock(with: "Read Extrme Mode Error", block: failedBlock)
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

            if !self.configPDOP() {
                self.operationFailedBlock(with: "Config PDOP Error", block: failedBlock)
                return
            }

            if !self.configExtrmeMode() {
                self.operationFailedBlock(with: "Config Extrme Mode Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    override func readPositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0843", taskID: .v2ReadLCPositioningTimeout, sucBlock: { returnData in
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
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(timeout)), byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0843", data: value, taskID: .v2ConfigLCPositioningTimeout, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPDOP() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0831", taskID: .v2ReadLCPDOP, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pdop = MKSBSwiftValue.string(result?["pdop"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configPDOP() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(MKSBSwiftValue.int(pdop)), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0831", data: value, taskID: .v2ConfigLCPDOP, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readExtrmeMode() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0801", taskID: .v2ReadLCGpsExtrmeModeStatus, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.extrmeMode = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configExtrmeMode() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0801",
                                                     data: (extrmeMode ?? false) ? "01" : "00",
                                                     taskID: .v2ConfigLCGpsExtrmeModeStatus,
                                                     sucBlock: {
                                                         success = true
                                                         self.v2Semaphore.signal()
                                                     }, failedBlock: { _ in
                                                         self.v2Semaphore.signal()
                                                     })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || MKSBSwiftValue.int(timeout) < 60 || MKSBSwiftValue.int(timeout) > 600 {
            return false
        }
        if !MKValid.isStringValid(pdop) || MKSBSwiftValue.int(pdop) < 5 || MKSBSwiftValue.int(pdop) > 100 {
            return false
        }
        return true
    }
}
