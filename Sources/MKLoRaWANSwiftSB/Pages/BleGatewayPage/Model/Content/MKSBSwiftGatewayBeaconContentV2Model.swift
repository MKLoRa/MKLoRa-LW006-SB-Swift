//
//  MKSBSwiftGatewayBeaconContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 iBeacon 上报内容(0x0750)数据源
//  对应 OC `MKSBGatewayBeaconContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayBeaconContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftBeaconContentPageProtocol {

    public var uuid: Bool = false

    public var major: Bool = false

    public var minor: Bool = false

    /// Measured RSSI@1M
    public var measured: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read iBeacon Content Error" }

    public override var configErrorMsg: String { "Config iBeacon Content Error" }

    public override var readCmd: String { "0750" }

    public override var configCmd: String { "0750" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBeaconContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBeaconContent }

    public override var bitCount: Int { 9 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayBeaconContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, uuid, major, minor, measured, advertising, response]
        }
        set {
            guard newValue.count >= 9 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            uuid = newValue[3]
            major = newValue[4]
            minor = newValue[5]
            measured = newValue[6]
            advertising = newValue[7]
            response = newValue[8]
        }
    }
}
