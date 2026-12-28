//
//  MKSBSwiftGatewayBXPAccContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-ACC 上报内容(0x0754)数据源
//  对应 OC `MKSBGatewayBXPAccContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayBXPAccContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftBXPAccContentPageProtocol {

    public var txPower: Bool = false

    public var rangingData: Bool = false

    public var advInterval: Bool = false

    public var sampleRate: Bool = false

    public var fullScale: Bool = false

    public var motionThreshold: Bool = false

    public var axisData: Bool = false

    public var battery: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-ACC Content Error" }

    public override var configErrorMsg: String { "Config BXP-ACC Content Error" }

    public override var readCmd: String { "0754" }

    public override var configCmd: String { "0754" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPAccContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPAccContent }

    public override var bitCount: Int { 13 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayBXPAccContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, txPower, rangingData, advInterval, battery,
             sampleRate, fullScale, motionThreshold, axisData, advertising, response]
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
            sampleRate = newValue[7]
            fullScale = newValue[8]
            motionThreshold = newValue[9]
            axisData = newValue[10]
            advertising = newValue[11]
            response = newValue[12]
        }
    }
}
