//
//  MKSBSwiftGatewayTimingScanV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）定时扫描&立即上报数据源
//  0x0710:扫描时长，范围 3~65535，单位 s
//  0x0711:定时扫描时间点，0~48 个，取值范围 1~144，单位 10 分钟，144 表示当天 24:00
//  对应 OC `MKSBGatewayTimingScanV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftGatewayTimingScanV2Model: NSObject, MKLoRaSwiftTimingImmediatelyPageProtocol {

    public var duration: String = ""

    public var pointList: [MKLoRaSwiftScanTimePointModel] = []

    private let v2ReadQueue = DispatchQueue(label: "gatewayTimingScanV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readDuration() {
                self.operationFailedBlock(with: "Read Scan Duration Error", block: failedBlock)
                return
            }
            if !self.readScanTimePoint() {
                self.operationFailedBlock(with: "Read Scan Time Point Error", block: failedBlock)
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
            if !self.configDuration() {
                self.operationFailedBlock(with: "Config Scan Duration Error", block: failedBlock)
                return
            }
            if !self.configScanTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Scan Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 扫描时间点分钟档位仅支持 00/10/20/30/40/50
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

    private func readDuration() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0710", taskID: .v2ReadGatewayTimingScanDuration, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.duration = MKSBSwiftValue.string(result?["duration"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDuration() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(duration) ?? 0), byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0710", data: value,
                                                     taskID: .v2ConfigGatewayTimingScanDuration, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readScanTimePoint() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0711", taskID: .v2ReadGatewayTimingScanTimePoint, sucBlock: { returnData in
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

    private func configScanTimePoint(_ pointList: [MKLoRaSwiftScanTimePointModel]) -> Bool {
        var success = false
        let value = MKSBSwiftGatewayTimePoint.timePointHexString(with: pointList)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0711", data: value,
                                                     taskID: .v2ConfigGatewayTimingScanTimePoint, sucBlock: {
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
        // 最多支持 48 个时间点
        if pointList.count > 48 {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "gatewayTimingScanParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
