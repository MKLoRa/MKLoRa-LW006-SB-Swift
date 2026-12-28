//
//  MKSBSwiftGatewaySettingV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关主参数数据源
//  对应 OC `MKSBGatewaySettingV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule

public class MKSBSwiftGatewaySettingV2Model: NSObject {

    /// 网关策略选择(0x0701)，只在 Scan&Report Strategies 页面配置，本页面仅读取，保存时不重复配置
    public var strategy: Int = 0

    /// 网关重复数据过滤规则(0x0702)，0:None，1:MAC，2:MAC+Type，3:MAC+RAW Data
    public var filter: Int = 0

    /// 扫描数据保留策略(0x0703)，0:优先保留当前周期，1:优先保留下一周期
    public var retainStrategy: Int = 0

    /// 扫描数据最大上报长度(0x0704)，115 或者 242
    public var maxLength: Int = 0

    /// BXP 设备可单独上报广播包(0x0705)
    public var bxpSeparateReport: Bool = false

    private let v2ReadQueue = DispatchQueue(label: "gatewaySettingV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Gateway Strategy Error", block: failedBlock)
                return
            }
            if !self.readFilter() {
                self.operationFailedBlock(with: "Read Duplicate Data Filter Error", block: failedBlock)
                return
            }
            if !self.readRetainStrategy() {
                self.operationFailedBlock(with: "Read Data Retention Strategy Error", block: failedBlock)
                return
            }
            if !self.readMaxReportLength() {
                self.operationFailedBlock(with: "Read Report Data Max Length Error", block: failedBlock)
                return
            }
            if !self.readBXPSeparateReport() {
                self.operationFailedBlock(with: "Read BXP Separate Report Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        // 网关策略只在 Scan&Report Strategies 页面配置，本页面不重复配置 0x0701
        v2ReadQueue.async {
            if !self.configFilter() {
                self.operationFailedBlock(with: "Config Duplicate Data Filter Error", block: failedBlock)
                return
            }
            if !self.configRetainStrategy() {
                self.operationFailedBlock(with: "Config Data Retention Strategy Error", block: failedBlock)
                return
            }
            if !self.configMaxReportLength() {
                self.operationFailedBlock(with: "Config Report Data Max Length Error", block: failedBlock)
                return
            }
            if !self.configBXPSeparateReport() {
                self.operationFailedBlock(with: "Config BXP Separate Report Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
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

    private func readFilter() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0702", taskID: .v2ReadGatewayDuplicateFilter, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.filter = MKSBSwiftValue.int(result?["filter"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilter() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(filter), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0702", data: value,
                                                     taskID: .v2ConfigGatewayDuplicateFilter, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRetainStrategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0703", taskID: .v2ReadGatewayRetainStrategy, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.retainStrategy = MKSBSwiftValue.int(result?["strategy"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRetainStrategy() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(retainStrategy), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0703", data: value,
                                                     taskID: .v2ConfigGatewayRetainStrategy, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMaxReportLength() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0704", taskID: .v2ReadGatewayMaxReportLength, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.maxLength = MKSBSwiftValue.int(result?["length"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMaxReportLength() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxLength), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0704", data: value,
                                                     taskID: .v2ConfigGatewayMaxReportLength, sucBlock: {
            success = true
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPSeparateReport() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0705", taskID: .v2ReadGatewayBXPSeparateReport, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.bxpSeparateReport = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPSeparateReport() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(bxpSeparateReport ? 1 : 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0705", data: value,
                                                     taskID: .v2ConfigGatewayBXPSeparateReport, sucBlock: {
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
            let error = NSError(domain: "gatewaySettingParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
