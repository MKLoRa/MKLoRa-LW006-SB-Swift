//
//  MKSBSwiftGatewayTofContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-TOF 上报内容(0x0759)数据源
//  对应 OC `MKSBGatewayTofContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayTofContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftTofContentPageProtocol {

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var mfg: Bool = false

    public var beacon: Bool = false

    public var battery: Bool = false

    public var ranging: Bool = false

    public var user: Bool = false

    public var subType: Bool = false

    public var deviceName: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-TOF Content Error" }

    public override var configErrorMsg: String { "Config BXP-TOF Content Error" }

    public override var readCmd: String { "0759" }

    public override var configCmd: String { "0759" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPTofContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPTofContent }

    public override var bitCount: Int { 12 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayTofContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, mfg, beacon, battery,
             ranging, user, subType, deviceName, advertising, response]
        }
        set {
            guard newValue.count >= 12 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            mfg = newValue[3]
            beacon = newValue[4]
            battery = newValue[5]
            ranging = newValue[6]
            user = newValue[7]
            subType = newValue[8]
            deviceName = newValue[9]
            advertising = newValue[10]
            response = newValue[11]
        }
    }
}
