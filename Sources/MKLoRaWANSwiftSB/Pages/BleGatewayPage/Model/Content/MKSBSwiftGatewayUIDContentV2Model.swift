//
//  MKSBSwiftGatewayUIDContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 EddyStone-UID 上报内容(0x0751)数据源
//  对应 OC `MKSBGatewayUIDContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayUIDContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftUIDContentPageProtocol {

    /// RSSI@0M
    public var measured: Bool = false

    public var namespaceID: Bool = false

    public var instanceID: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read EddyStone-UID Content Error" }

    public override var configErrorMsg: String { "Config EddyStone-UID Content Error" }

    public override var readCmd: String { "0751" }

    public override var configCmd: String { "0751" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayUIDContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayUIDContent }

    public override var bitCount: Int { 8 }

    public override var configByteLen: Int { 1 }

    public override var errorDomain: String { "gatewayUIDContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, measured, namespaceID, instanceID, advertising, response]
        }
        set {
            guard newValue.count >= 8 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            measured = newValue[3]
            namespaceID = newValue[4]
            instanceID = newValue[5]
            advertising = newValue[6]
            response = newValue[7]
        }
    }
}
