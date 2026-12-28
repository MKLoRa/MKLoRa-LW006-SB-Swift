//
//  MKSBSwiftGatewayBXPTHContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-T&H 上报内容(0x0755)数据源
//  对应 OC `MKSBGatewayBXPTHContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayBXPTHContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftBXPTHContentPageProtocol {

    public var txPower: Bool = false

    public var rangingData: Bool = false

    public var advInterval: Bool = false

    public var temperature: Bool = false

    public var humidity: Bool = false

    public var battery: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-T&H Content Error" }

    public override var configErrorMsg: String { "Config BXP-T&H Content Error" }

    public override var readCmd: String { "0755" }

    public override var configCmd: String { "0755" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPTHContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPTHContent }

    public override var bitCount: Int { 11 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayBXPTHContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, txPower, rangingData, advInterval, battery,
             temperature, humidity, advertising, response]
        }
        set {
            guard newValue.count >= 11 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            txPower = newValue[3]
            rangingData = newValue[4]
            advInterval = newValue[5]
            battery = newValue[6]
            temperature = newValue[7]
            humidity = newValue[8]
            advertising = newValue[9]
            response = newValue[10]
        }
    }
}
