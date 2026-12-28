//
//  MKSBSwiftGatewayTLMContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 EddyStone-TLM 上报内容(0x0753)数据源
//  对应 OC `MKSBGatewayTLMContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayTLMContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftTLMContentPageProtocol {

    public var version: Bool = false

    public var battery: Bool = false

    public var temperature: Bool = false

    public var ADV_CNT: Bool = false

    public var SEC_CNT: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read EddyStone-TLM Content Error" }

    public override var configErrorMsg: String { "Config EddyStone-TLM Content Error" }

    public override var readCmd: String { "0753" }

    public override var configCmd: String { "0753" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayTLMContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayTLMContent }

    public override var bitCount: Int { 10 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayTLMContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, version, battery, temperature, ADV_CNT, SEC_CNT, advertising, response]
        }
        set {
            guard newValue.count >= 10 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            version = newValue[3]
            battery = newValue[4]
            temperature = newValue[5]
            ADV_CNT = newValue[6]
            SEC_CNT = newValue[7]
            advertising = newValue[8]
            response = newValue[9]
        }
    }
}
