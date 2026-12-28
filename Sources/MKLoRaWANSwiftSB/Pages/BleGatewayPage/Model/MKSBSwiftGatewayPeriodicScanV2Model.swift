//
//  MKSBSwiftGatewayPeriodicScanV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）定期扫描&立即上报数据源
//  0x0718:4 字节，Byte0~1 扫描时长(3~65535s)，Byte2~3 扫描间隔(3~65535s)，扫描时长≤扫描间隔
//  对应 OC `MKSBGatewayPeriodicScanV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftGatewayPeriodicScanV2Model: NSObject, MKLoRaSwiftPeriodicImmediatelyPageProtocol {

    public var duration: String = ""

    public var interval: String = ""

    private let v2ReadQueue = DispatchQueue(label: "gatewayPeriodicScanV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readScanParams() {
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
            if !self.configScanParams() {
                self.operationFailedBlock(with: "Config Scan Parameters Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readScanParams() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0718", taskID: .v2ReadGatewayPeriodicScanParams, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.duration = MKSBSwiftValue.string(result?["duration"])
            self.interval = MKSBSwiftValue.string(result?["interval"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configScanParams() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(duration) ?? 0), byteLen: 2)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(interval) ?? 0), byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0718", data: value,
                                                     taskID: .v2ConfigGatewayPeriodicScanParams, sucBlock: {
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
        if !MKValid.isStringValid(duration) || (Int(duration) ?? 0) < 3 || (Int(duration) ?? 0) > 65535 {
            return false
        }
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 3 || (Int(interval) ?? 0) > 65535 {
            return false
        }
        // 扫描时长不能大于扫描间隔
        if (Int(duration) ?? 0) > (Int(interval) ?? 0) {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "gatewayPeriodicScanParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
