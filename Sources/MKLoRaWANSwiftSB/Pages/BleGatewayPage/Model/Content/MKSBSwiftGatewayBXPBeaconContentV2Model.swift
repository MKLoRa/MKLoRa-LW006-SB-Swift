//
//  MKSBSwiftGatewayBXPBeaconContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-iBeacon 上报内容(0x075B)数据源
//  对应 OC `MKSBGatewayBXPBeaconContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayBXPBeaconContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftBXPBeaconContentPageProtocol {

    public var uuid: Bool = false

    public var major: Bool = false

    public var minor: Bool = false

    /// Measured RSSI@1M
    public var measured: Bool = false

    public var txPower: Bool = false

    public var advInterval: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-iBeacon Content Error" }

    public override var configErrorMsg: String { "Config BXP-iBeacon Content Error" }

    public override var readCmd: String { "075B" }

    public override var configCmd: String { "075B" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPBeaconContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPBeaconContent }

    public override var bitCount: Int { 11 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayBXPBeaconContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, uuid, major, minor, measured, txPower, advInterval,
             advertising, response]
        }
        set {
            guard newValue.count >= 11 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            uuid = newValue[3]
            major = newValue[4]
            minor = newValue[5]
            measured = newValue[6]
            txPower = newValue[7]
            advInterval = newValue[8]
            advertising = newValue[9]
            response = newValue[10]
        }
    }
}
