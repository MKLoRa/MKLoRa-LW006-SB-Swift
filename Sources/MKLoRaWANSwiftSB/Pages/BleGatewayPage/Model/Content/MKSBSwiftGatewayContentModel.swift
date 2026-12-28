//
//  MKSBSwiftGatewayContentModel.swift
//  MKLoRaWANSwiftSB
//
//  蓝牙网关各类型上报内容（Payload Contents）公共数据源。
//  各子类只描述命令字、OperatID 与位顺序，读写流程与 OC 保持一致。
//

import UIKit

import MKBaseSwiftModule

public class MKSBSwiftGatewayContentModel: NSObject {

    /// 读取失败提示文案
    public var readErrorMsg: String { "" }

    /// 配置失败提示文案
    public var configErrorMsg: String { "" }

    public var readCmd: String { "" }

    public var configCmd: String { "" }

    public var readTaskID: MKSBSwiftTaskOperationID { .default }

    public var configTaskID: MKSBSwiftTaskOperationID { .default }

    /// 页面上的位数量，设备返回的位数量不足时不下发更新
    public var bitCount: Int { 0 }

    /// 下发时占用的字节数
    public var configByteLen: Int { 1 }

    public var errorDomain: String { "" }

    /// 页面位顺序（Bit0 开始）
    public var bitList: [Bool] {
        get { [] }
        set {}
    }

    private let v2ReadQueue = DispatchQueue(label: "gatewayContentV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readContent() {
                self.operationFailedBlock(with: self.readErrorMsg, block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.configContent() {
                self.operationFailedBlock(with: self.configErrorMsg, block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// MAC、RSSI、时间戳、广播包原始数据均为扩展字段，默认需要显示
    public func contentPageShowExtendedFields() -> Bool {
        true
    }

    // MARK: - interface

    private func readContent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd(readCmd, taskID: readTaskID, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let contentList = result?["bitList"] as? [Bool] ?? []
            if contentList.count >= self.bitCount {
                self.bitList = contentList
            }
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configContent() -> Bool {
        var success = false
        let value = hexString(with: bitList, byteLen: configByteLen)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd(configCmd, data: value, taskID: configTaskID, sucBlock: {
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
        let domain = errorDomain
        DispatchQueue.main.async {
            let error = NSError(domain: domain, code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    /// 按 Bit0 开始拼接下发数据，每个字节的最低位为 Bit0
    private func hexString(with bitList: [Bool], byteLen: Int) -> String {
        var value = ""
        for i in 0 ..< byteLen {
            var byteValue = 0
            for bit in 0 ..< 8 {
                let index = i * 8 + bit
                if index < bitList.count, bitList[index] {
                    byteValue |= (1 << bit)
                }
            }
            value += String(format: "%02x", byteValue)
        }
        return value
    }
}
