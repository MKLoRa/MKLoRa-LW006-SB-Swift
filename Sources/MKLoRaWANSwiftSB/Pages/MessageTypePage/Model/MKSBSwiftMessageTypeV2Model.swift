//
//  MKSBSwiftMessageTypeV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）Message Type Settings 数据源
//  对应 OC `MKSBMessageTypeV2Model` / `MKSBMessageTypeV2ItemModel`
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule

/// 各类载荷上行配置元素，页面按照该数组顺序渲染 section
public class MKSBSwiftMessageTypeV2ItemModel: NSObject {

    /// section 标题，例如 Device Info Payload
    public var title: String = ""

    /// 该载荷对应的命令码，例如 0550
    public var cmd: String = ""

    public var readOperationID: MKSBSwiftTaskOperationID = .default

    public var configOperationID: MKSBSwiftTaskOperationID = .default

    /// 0:Unconfirmed（非确认帧），1:Confirmed（确认帧）
    public var type: Int = 0

    /// 0~3，页面显示值，下发时 +1
    public var maxTimes: Int = 0
}

public class MKSBSwiftMessageTypeV2Model: NSObject {

    private var itemList: [MKSBSwiftMessageTypeV2ItemModel] = []

    private let v2ReadQueue = DispatchQueue(label: "MessageTypeV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public var dataList: [MKSBSwiftMessageTypeV2ItemModel] {
        if itemList.isEmpty {
            itemList.append(item(title: "Device Info Payload",
                                 cmd: "0550",
                                 readOperation: .v2ReadDeviceInfoPayloadConfig,
                                 configOperation: .v2ConfigDeviceInfoPayloadConfig))
            itemList.append(item(title: "Heartbeat Payload",
                                 cmd: "0551",
                                 readOperation: .v2ReadHeartbeatPayloadConfig,
                                 configOperation: .v2ConfigHeartbeatPayloadConfig))
            itemList.append(item(title: "Low Power Payload",
                                 cmd: "0552",
                                 readOperation: .v2ReadLowPowerPayloadConfig,
                                 configOperation: .v2ConfigLowPowerPayloadConfig))
            itemList.append(item(title: "Shutdown Payload",
                                 cmd: "0553",
                                 readOperation: .v2ReadShutdownPayloadConfig,
                                 configOperation: .v2ConfigShutdownPayloadConfig))
            itemList.append(item(title: "Event Payload",
                                 cmd: "0554",
                                 readOperation: .v2ReadEventPayloadConfig,
                                 configOperation: .v2ConfigEventPayloadConfig))
            itemList.append(item(title: "Positioning Payload",
                                 cmd: "0555",
                                 readOperation: .v2ReadPositioningPayloadConfig,
                                 configOperation: .v2ConfigPositioningPayloadConfig))
            itemList.append(item(title: "Battery Consumption Payload",
                                 cmd: "0556",
                                 readOperation: .v2ReadBatteryPayloadConfig,
                                 configOperation: .v2ConfigBatteryPayloadConfig))
            itemList.append(item(title: "Local Storage Payload",
                                 cmd: "055A",
                                 readOperation: .v2ReadLocalStoragePayloadConfig,
                                 configOperation: .v2ConfigLocalStoragePayloadConfig))
            itemList.append(item(title: "GPS Limit Payload",
                                 cmd: "055B",
                                 readOperation: .v2ReadGPSLimitPayloadConfig,
                                 configOperation: .v2ConfigGPSLimitPayloadConfig))
            itemList.append(item(title: "BLE Gateway Payload",
                                 cmd: "055C",
                                 readOperation: .v2ReadGatewayPayloadConfig,
                                 configOperation: .v2ConfigGatewayPayloadConfig))
            itemList.append(item(title: "Product Config Payload",
                                 cmd: "055D",
                                 readOperation: .v2ReadProductConfigPayloadConfig,
                                 configOperation: .v2ConfigProductConfigPayloadConfig))
        }
        return itemList
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            for item in self.dataList {
                if !self.readPayload(with: item) {
                    self.operationFailedBlock(with: "Read \(item.title) Error", block: failedBlock)
                    return
                }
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
            for item in self.dataList {
                if !self.configPayload(with: item) {
                    self.operationFailedBlock(with: "Config \(item.title) Error", block: failedBlock)
                    return
                }
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPayload(with item: MKSBSwiftMessageTypeV2ItemModel) -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd(item.cmd, taskID: item.readOperationID, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            // Byte0:确认帧开关，Byte1:确认帧传输次数(1~4)
            item.type = (MKSBSwiftValue.bool(result?["type"]) ? 1 : 0)
            item.maxTimes = MKSBSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPayload(with item: MKSBSwiftMessageTypeV2ItemModel) -> Bool {
        var success = false
        // 页面次数为从 0 开始的索引，下发时 +1
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(item.type), byteLen: 1)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(item.maxTimes + 1), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd(item.cmd, data: value, taskID: item.configOperationID, sucBlock: {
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
            let error = NSError(domain: "MessageTypeParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        for item in dataList {
            if item.type != 0 && item.type != 1 {
                return false
            }
            if item.maxTimes < 0 || item.maxTimes > 3 {
                return false
            }
        }
        return true
    }

    private func item(title: String,
                      cmd: String,
                      readOperation: MKSBSwiftTaskOperationID,
                      configOperation: MKSBSwiftTaskOperationID) -> MKSBSwiftMessageTypeV2ItemModel {
        let item = MKSBSwiftMessageTypeV2ItemModel()
        item.title = title
        item.cmd = cmd
        item.readOperationID = readOperation
        item.configOperationID = configOperation
        return item
    }
}
