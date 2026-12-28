//
//  MKSBSwiftGatewayPirContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-PIR 上报内容(0x075A)数据源
//  对应 OC `MKSBGatewayPirContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayPirContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftPirContentPageProtocol {

    public var pirDelayResponse: Bool = false

    public var doorStatus: Bool = false

    public var sensorSensitivity: Bool = false

    public var sensorDetection: Bool = false

    public var battery: Bool = false

    public var major: Bool = false

    public var minor: Bool = false

    public var rssi1m: Bool = false

    public var deviceName: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-PIR Content Error" }

    public override var configErrorMsg: String { "Config BXP-PIR Content Error" }

    public override var readCmd: String { "075A" }

    public override var configCmd: String { "075A" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPPirContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPPirContent }

    public override var bitCount: Int { 14 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayPirContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, pirDelayResponse, doorStatus, sensorSensitivity,
             sensorDetection, battery, major, minor, rssi1m, deviceName, advertising, response]
        }
        set {
            guard newValue.count >= 14 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            pirDelayResponse = newValue[3]
            doorStatus = newValue[4]
            sensorSensitivity = newValue[5]
            sensorDetection = newValue[6]
            battery = newValue[7]
            major = newValue[8]
            minor = newValue[9]
            rssi1m = newValue[10]
            deviceName = newValue[11]
            advertising = newValue[12]
            response = newValue[13]
        }
    }
}
