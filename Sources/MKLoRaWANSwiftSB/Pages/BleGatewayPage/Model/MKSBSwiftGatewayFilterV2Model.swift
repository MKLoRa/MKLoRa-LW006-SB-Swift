//
//  MKSBSwiftGatewayFilterV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关扫描过滤参数数据源
//  对应 OC `MKSBGatewayFilterV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule

public class MKSBSwiftGatewayFilterV2Model: NSObject {

    /// RSSI 过滤规则(0x0B01)，范围 -127~0，默认为 -127
    public var rssi: String = "-127"

    /// 广播内容过滤逻辑(0x0B02)，0:不过滤，1:MAC，2:ADV Name，3:RAW DATA，
    /// 4:ADV name&Raw data，5:MAC&ADV name&Raw data，6:ADV name | Raw data，默认为 4
    public var relationship: Int = 4

    /// 设备类型过滤开关(0x0B03)，共 14 个开关，顺序为:
    /// Other、iBeacon、EddyStone-UID、EddyStone-URL、EddyStone-TLM、BXP-ACC、BXP-T&H、
    /// BXP-T&S、BXP-DeviceInfo、BXP-Button、BXP-PIR、BXP-TOF、BXP-iBeacon、NanoBeacon，默认全部开启
    public var deviceTypeList: [Bool] = Array(repeating: true, count: 14)

    private let v2ReadQueue = DispatchQueue(label: "gatewayFilterV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readRssiFilter() {
                self.operationFailedBlock(with: "Read RSSI Filter Error", block: failedBlock)
                return
            }
            if !self.readFilterRelationship() {
                self.operationFailedBlock(with: "Read ADV Content Filter Logic Error", block: failedBlock)
                return
            }
            if !self.readDeviceTypeFilter() {
                self.operationFailedBlock(with: "Read Device Type Filter Error", block: failedBlock)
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
            if !self.configRssiFilter() {
                self.operationFailedBlock(with: "Config RSSI Filter Error", block: failedBlock)
                return
            }
            if !self.configFilterRelationship() {
                self.operationFailedBlock(with: "Config ADV Content Filter Logic Error", block: failedBlock)
                return
            }
            if !self.configDeviceTypeFilter() {
                self.operationFailedBlock(with: "Config Device Type Filter Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readRssiFilter() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0B01", taskID: .v2ReadGatewayRssiFilter, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            // 设备返回的是有符号数字，页面按字符串显示
            self.rssi = "\(MKSBSwiftValue.int(result?["rssi"]))"
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRssiFilter() -> Bool {
        var success = false
        // RSSI 为有符号数，按单字节补码下发
        let value = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(Int(rssi) ?? 0)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0B01", data: value,
                                                     taskID: .v2ConfigGatewayRssiFilter, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRelationship() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0B02", taskID: .v2ReadGatewayFilterRelationship, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.relationship = MKSBSwiftValue.int(result?["relationship"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRelationship() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0B02", data: value,
                                                     taskID: .v2ConfigGatewayFilterRelationship, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceTypeFilter() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0B03", taskID: .v2ReadGatewayDeviceTypeFilter, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let statusList = result?["statusList"] as? [Bool] ?? []
            if statusList.count >= 14 {
                self.deviceTypeList = statusList
            }
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDeviceTypeFilter() -> Bool {
        var success = false
        var value = ""
        for status in deviceTypeList {
            value += (status ? "01" : "00")
        }
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0B03", data: value,
                                                     taskID: .v2ConfigGatewayDeviceTypeFilter, sucBlock: {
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
            let error = NSError(domain: "gatewayFilterParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(rssi) {
            return false
        }
        if rssi == "-" {
            return false
        }
        let rssiValue = Int(rssi) ?? 0
        if rssiValue < -127 || rssiValue > 0 {
            return false
        }
        if relationship < 0 || relationship > 6 {
            return false
        }
        return true
    }
}
