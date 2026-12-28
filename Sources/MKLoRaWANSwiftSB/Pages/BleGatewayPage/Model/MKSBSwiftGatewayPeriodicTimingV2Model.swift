//
//  MKSBSwiftGatewayPeriodicTimingV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）定期扫描&定时上报数据源
//  0x0740:4 字节，Byte0~1 扫描时长(3~65535s)，Byte2~3 扫描间隔(3~65535s)，扫描时长≤扫描间隔
//  0x0741:定时上报时间点，0~24 个，取值范围 1~144，单位 10 分钟，144 表示当天 24:00
//  对应 OC `MKSBGatewayPeriodicTimingV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftGatewayPeriodicTimingV2Model: NSObject, MKLoRaSwiftPeriodicTimingPageProtocol {

    public var duration: String = ""

    public var interval: String = ""

    public var pointList: [MKLoRaSwiftScanTimePointModel] = []

    private let v2ReadQueue = DispatchQueue(label: "gatewayPeriodicTimingV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readScanParams() {
                self.operationFailedBlock(with: "Read Scan Parameters Error", block: failedBlock)
                return
            }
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
            if !self.configScanParams() {
                self.operationFailedBlock(with: "Config Scan Parameters Error", block: failedBlock)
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

    private func readScanParams() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0740", taskID: .v2ReadGatewayPeriodicScanReportScanParams, sucBlock: { returnData in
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
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0740", data: value,
                                                     taskID: .v2ConfigGatewayPeriodicScanReportScanParams, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportTimePoint() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0741", taskID: .v2ReadGatewayPeriodicScanReportReportPoint, sucBlock: { returnData in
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
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0741", data: value,
                                                     taskID: .v2ConfigGatewayPeriodicScanReportReportPoint, sucBlock: {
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
        // 最多支持 24 个上报时间点
        if pointList.count > 24 {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "gatewayPeriodicTimingParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
