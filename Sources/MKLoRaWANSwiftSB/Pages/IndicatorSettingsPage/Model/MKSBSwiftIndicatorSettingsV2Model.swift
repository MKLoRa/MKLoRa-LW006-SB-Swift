//
//  MKSBSwiftIndicatorSettingsV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）指示灯设置数据源
//  对应 OC `MKSBIndicatorSettingsV2Model`
//

import UIKit

import MKBaseSwiftModule

public class MKSBSwiftIndicatorSettingsV2Model: NSObject {

    public var deviceState: Bool = false

    public var lowPower: Bool = false

    public var charging: Bool = false

    public var fullCharge: Bool = false

    public var bluetoothConnection: Bool = false

    public var networkCheck: Bool = false

    public var inFix: Bool = false

    public var fixSuccessful: Bool = false

    public var failToFix: Bool = false

    public var alertAlarm: Bool = false

    public var sosAlarm: Bool = false

    private let v2ReadQueue = DispatchQueue(label: "indicatorSettingsV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let statusList = result?["statusList"] as? [Bool] ?? []
            if statusList.count >= 11 {
                self.deviceState = statusList[0]
                self.lowPower = statusList[1]
                self.charging = statusList[2]
                self.fullCharge = statusList[3]
                self.bluetoothConnection = statusList[4]
                self.networkCheck = statusList[5]
                self.inFix = statusList[6]
                self.fixSuccessful = statusList[7]
                self.failToFix = statusList[8]
                self.alertAlarm = statusList[9]
                self.sosAlarm = statusList[10]
            }
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        let statusList = [deviceState, lowPower, charging, fullCharge,
                          bluetoothConnection, networkCheck, inFix,
                          fixSuccessful, failToFix, alertAlarm, sosAlarm]
        MKSBSwiftV2Interface.sb_v2_configIndicatorSettings(statusList, sucBlock: {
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
            let error = NSError(domain: "indicatorSettingsParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
