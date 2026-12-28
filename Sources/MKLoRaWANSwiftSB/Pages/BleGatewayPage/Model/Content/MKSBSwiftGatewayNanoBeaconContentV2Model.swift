//
//  MKSBSwiftGatewayNanoBeaconContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 NanoBeacon Info 上报内容(0x075D)数据源
//  对应 OC `MKSBGatewayNanoBeaconContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayNanoBeaconContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftNanoBeaconContentPageProtocol {

    public var mfgID: Bool = false

    public var advType: Bool = false

    public var voltage: Bool = false

    public var temperature: Bool = false

    public var secCnt: Bool = false

    public var triggerStatus: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read NanoBeacon Info Content Error" }

    public override var configErrorMsg: String { "Config NanoBeacon Info Content Error" }

    public override var readCmd: String { "075D" }

    public override var configCmd: String { "075D" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayNanoBeaconContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayNanoBeaconContent }

    public override var bitCount: Int { 10 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayNanoBeaconContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, mfgID, advType, voltage,
             temperature, secCnt, triggerStatus, advertising]
        }
        set {
            guard newValue.count >= 10 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            mfgID = newValue[3]
            advType = newValue[4]
            voltage = newValue[5]
            temperature = newValue[6]
            secCnt = newValue[7]
            triggerStatus = newValue[8]
            advertising = newValue[9]
        }
    }
}
