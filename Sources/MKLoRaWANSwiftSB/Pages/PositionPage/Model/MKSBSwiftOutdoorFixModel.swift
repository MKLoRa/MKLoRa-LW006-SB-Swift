//
//  MKSBSwiftOutdoorFixModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Outdoor Fix 页数据模型（对应 OC `MKSBOutdoorFixModel`）
public class MKSBSwiftOutdoorFixModel: NSObject, MKLoRaSwiftOutdoorFixPageProtocol {

    /// 1 ~ 100
    public var bleInterval: String = ""

    /// 1 ~ 14400
    public var gpsInterval: String = ""

    private let readQueue = DispatchQueue(label: "outdoorFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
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

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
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

    // MARK: - interface（子类覆写）

    func readOutdoorBLEReportInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readOutdoorBLEReportInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.bleInterval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configOutdoorBLEReportInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configOutdoorBLEReportInterval(MKSBSwiftValue.int(bleInterval), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readOutdoorGPSReportInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readOutdoorGPSReportInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.gpsInterval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configOutdoorGPSReportInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configOutdoorGPSReportInterval(MKSBSwiftValue.int(gpsInterval), sucBlock: {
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
            let error = NSError(domain: "OutdoorFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        if !MKValid.isStringValid(bleInterval) || MKSBSwiftValue.int(bleInterval) < 1 || MKSBSwiftValue.int(bleInterval) > 100 {
            return false
        }
        if !MKValid.isStringValid(gpsInterval) || MKSBSwiftValue.int(gpsInterval) < 1 || MKSBSwiftValue.int(gpsInterval) > 14400 {
            return false
        }
        return true
    }
}
