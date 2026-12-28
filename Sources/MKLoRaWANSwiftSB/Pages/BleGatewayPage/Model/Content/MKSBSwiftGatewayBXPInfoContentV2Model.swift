//
//  MKSBSwiftGatewayBXPInfoContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-DeviceInfo 上报内容(0x0756)数据源
//  对应 OC `MKSBGatewayBXPInfoContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayBXPInfoContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftBXPInfoContentPageProtocol {

    public var txPower: Bool = false

    public var rangingData: Bool = false

    public var advInterval: Bool = false

    public var battery: Bool = false

    public var deviceProperty: Bool = false

    public var switchStatus: Bool = false

    public var firmwareVersion: Bool = false

    public var deviceName: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-DeviceInfo Content Error" }

    public override var configErrorMsg: String { "Config BXP-DeviceInfo Content Error" }

    public override var readCmd: String { "0756" }

    public override var configCmd: String { "0756" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPInfoContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPInfoContent }

    public override var bitCount: Int { 13 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayBXPInfoContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, txPower, rangingData, advInterval, battery,
             deviceProperty, switchStatus, firmwareVersion, deviceName, advertising, response]
        }
        set {
            guard newValue.count >= 13 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            txPower = newValue[3]
            rangingData = newValue[4]
            advInterval = newValue[5]
            battery = newValue[6]
            deviceProperty = newValue[7]
            switchStatus = newValue[8]
            firmwareVersion = newValue[9]
            deviceName = newValue[10]
            advertising = newValue[11]
            response = newValue[12]
        }
    }
}
