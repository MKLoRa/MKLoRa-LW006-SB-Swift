//
//  MKSBSwiftGatewayScanAlwaysReportV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）扫描常开&定时上报数据源
//  0x0730:定时上报时间点，0~24 个，取值范围 1~144，单位 10 分钟，144 表示当天 24:00
//  对应 OC `MKSBGatewayScanAlwaysReportV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftGatewayScanAlwaysReportV2Model: NSObject, MKLoRaSwiftScanTimingPageProtocol {

    public var pointList: [MKLoRaSwiftScanTimePointModel] = []

    private let v2ReadQueue = DispatchQueue(label: "gatewayScanAlwaysReportV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readReportTimePoint() {
                self.operationFailedBlock(with: "Read Report Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftScanTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.validParams(pointList) {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configReportTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Report Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 时间点分钟档位仅支持 00/10/20/30/40/50
    public func timePointMinuteGearList() -> [String]? {
        ["00", "10", "20", "30", "40", "50"]
    }

    // MARK: - 设备时间同步

    public func configDeviceTime(recordTime: Int64,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftV2Interface.sb_v2_configDeviceTime(recordTime, sucBlock: {
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - interface

    private func readReportTimePoint() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0730", taskID: .v2ReadGatewayScanAlwaysReportTimePoint, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let valueList = result?["pointList"] as? [Int] ?? []
            self.pointList = MKSBSwiftGatewayTimePoint.timePointList(with: valueList)
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportTimePoint(_ pointList: [MKLoRaSwiftScanTimePointModel]) -> Bool {
        var success = false
        let value = MKSBSwiftGatewayTimePoint.timePointHexString(with: pointList)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0730", data: value,
                                                     taskID: .v2ConfigGatewayScanAlwaysReportTimePoint, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func validParams(_ pointList: [MKLoRaSwiftScanTimePointModel]) -> Bool {
        // 最多支持 24 个时间点
        if pointList.count > 24 {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "gatewayScanAlwaysReportParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
