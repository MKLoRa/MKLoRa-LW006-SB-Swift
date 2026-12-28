//
//  MKSBSwiftGatewayScanReportV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）Scan&Report Strategies 数据源
//  网关策略 0x0701 在此页面读写，7 个子页面分别对应 0x0710~0x0741
//  对应 OC `MKSBGatewayScanReportV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftGatewayScanReportV2Model: NSObject, MKLoRaSwiftScanReportPageProtocol {

    /// 0:No Scan & No report
    /// 1:Timing scan & Immediately report
    /// 2:Periodic scan & Immediately report
    /// 3:Scan always on & Periodic report
    /// 4:Periodic scan & Periodic report
    /// 5:Scan always on & Timing report
    /// 6:Timing scan & Timing report
    /// 7:Periodic scan & Timing report
    public var strategy: Int = 0

    private let v2ReadQueue = DispatchQueue(label: "gatewayScanReportV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Gateway Strategy Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Gateway Strategy Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 各扫描策略子页面的业务 Model
    /// - Parameter row: 子页面在列表中的行号
    public func scanReportPageChildProtocol(row: Int) -> Any? {
        if row == 0 {
            // 定时扫描&立即上报
            return MKSBSwiftGatewayTimingScanV2Model()
        }
        if row == 1 {
            // 定期扫描&立即上报
            return MKSBSwiftGatewayPeriodicScanV2Model()
        }
        if row == 2 {
            // 扫描常开&定期上报
            return MKSBSwiftGatewayScanAlwaysV2Model()
        }
        if row == 3 {
            // 定期扫描&定期上报
            return MKSBSwiftGatewayPeriodicScanReportV2Model()
        }
        if row == 4 {
            // 扫描常开&定时上报
            return MKSBSwiftGatewayScanAlwaysReportV2Model()
        }
        if row == 5 {
            // 定时扫描&定时上报
            return MKSBSwiftGatewayTimingReportV2Model()
        }
        if row == 6 {
            // 定期扫描&定时上报
            return MKSBSwiftGatewayPeriodicTimingV2Model()
        }
        return nil
    }

    // MARK: - interface

    private func readStrategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0701", taskID: .v2ReadGatewayStrategy, sucBlock: { returnData in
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

    private func configStrategy() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0701", data: value,
                                                     taskID: .v2ConfigGatewayStrategy, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "gatewayScanReportParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
