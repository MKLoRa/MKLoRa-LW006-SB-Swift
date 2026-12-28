//
//  MKSBSwiftGatewayPeriodicScanReportV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）定期扫描&定期上报数据源
//  0x0728:6 字节，Byte0~1 扫描时长，Byte2~3 扫描间隔，Byte4~5 上报间隔，
//  范围均为 3~65535s，扫描时长≤扫描间隔≤上报间隔
//  对应 OC `MKSBGatewayPeriodicScanReportV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftGatewayPeriodicScanReportV2Model: NSObject, MKLoRaSwiftPeriodicScanPageProtocol {

    public var scanDuration: String = ""

    public var scanInterval: String = ""

    public var reportInterval: String = ""

    private let v2ReadQueue = DispatchQueue(label: "gatewayPeriodicScanReportV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readScanReportParams() {
                self.operationFailedBlock(with: "Read Scan Parameters Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configScanReportParams() {
                self.operationFailedBlock(with: "Config Scan Parameters Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readScanReportParams() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0728", taskID: .v2ReadGatewayPeriodicScanReportParams, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.scanDuration = MKSBSwiftValue.string(result?["duration"])
            self.scanInterval = MKSBSwiftValue.string(result?["interval"])
            self.reportInterval = MKSBSwiftValue.string(result?["reportInterval"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configScanReportParams() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(scanDuration) ?? 0), byteLen: 2)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(scanInterval) ?? 0), byteLen: 2)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(reportInterval) ?? 0), byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0728", data: value,
                                                     taskID: .v2ConfigGatewayPeriodicScanReportParams, sucBlock: {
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
        if !MKValid.isStringValid(scanDuration) || (Int(scanDuration) ?? 0) < 3 || (Int(scanDuration) ?? 0) > 65535 {
            return false
        }
        if !MKValid.isStringValid(scanInterval) || (Int(scanInterval) ?? 0) < 3 || (Int(scanInterval) ?? 0) > 65535 {
            return false
        }
        if !MKValid.isStringValid(reportInterval) || (Int(reportInterval) ?? 0) < 3 || (Int(reportInterval) ?? 0) > 65535 {
            return false
        }
        // 扫描时长≤扫描间隔≤上报间隔
        if (Int(scanDuration) ?? 0) > (Int(scanInterval) ?? 0) {
            return false
        }
        if (Int(scanInterval) ?? 0) > (Int(reportInterval) ?? 0) {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "gatewayPeriodicScanReportParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
