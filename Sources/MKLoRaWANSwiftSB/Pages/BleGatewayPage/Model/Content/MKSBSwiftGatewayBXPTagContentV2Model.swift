//
//  MKSBSwiftGatewayBXPTagContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-T&S 上报内容(0x0757)数据源
//  对应 OC `MKSBGatewayBXPTagContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayBXPTagContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftBXPTagContentPageProtocol {

    public var sensorStatus: Bool = false

    public var hallCount: Bool = false

    public var motionCount: Bool = false

    public var axisData: Bool = false

    public var battery: Bool = false

    public var tagID: Bool = false

    public var deviceName: Bool = false

    public var temperature: Bool = false

    public var humidity: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-T&S Content Error" }

    public override var configErrorMsg: String { "Config BXP-T&S Content Error" }

    public override var readCmd: String { "0757" }

    public override var configCmd: String { "0757" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPTagContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPTagContent }

    public override var bitCount: Int { 14 }

    public override var configByteLen: Int { 2 }

    public override var errorDomain: String { "gatewayBXPTagContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, sensorStatus, hallCount, motionCount, axisData,
             temperature, humidity, battery, tagID, deviceName, advertising, response]
        }
        set {
            guard newValue.count >= 14 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            sensorStatus = newValue[3]
            hallCount = newValue[4]
            motionCount = newValue[5]
            axisData = newValue[6]
            temperature = newValue[7]
            humidity = newValue[8]
            battery = newValue[9]
            tagID = newValue[10]
            deviceName = newValue[11]
            advertising = newValue[12]
            response = newValue[13]
        }
    }
}
