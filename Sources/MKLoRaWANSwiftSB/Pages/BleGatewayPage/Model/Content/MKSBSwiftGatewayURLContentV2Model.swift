//
//  MKSBSwiftGatewayURLContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 EddyStone-URL 上报内容(0x0752)数据源
//  对应 OC `MKSBGatewayURLContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayURLContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftURLContentPageProtocol {

    /// RSSI@0M
    public var measured: Bool = false

    public var url: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read EddyStone-URL Content Error" }

    public override var configErrorMsg: String { "Config EddyStone-URL Content Error" }

    public override var readCmd: String { "0752" }

    public override var configCmd: String { "0752" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayURLContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayURLContent }

    public override var bitCount: Int { 7 }

    public override var configByteLen: Int { 1 }

    public override var errorDomain: String { "gatewayURLContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, measured, url, advertising, response]
        }
        set {
            guard newValue.count >= 7 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            measured = newValue[3]
            url = newValue[4]
            advertising = newValue[5]
            response = newValue[6]
        }
    }
}
