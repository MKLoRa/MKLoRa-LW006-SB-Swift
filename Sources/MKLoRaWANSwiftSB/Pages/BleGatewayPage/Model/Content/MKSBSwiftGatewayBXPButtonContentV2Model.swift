//
//  MKSBSwiftGatewayBXPButtonContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关 BXP-Button 上报内容(0x075C)数据源
//  对应 OC `MKSBGatewayBXPButtonContentV2Model`
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayBXPButtonContentV2Model: MKSBSwiftGatewayContentModel, MKLoRaSwiftBXPButtonContentPageProtocol {

    public var frameType: Bool = false

    public var statusFlag: Bool = false

    public var triggerCount: Bool = false

    public var deviceID: Bool = false

    public var firmwareType: Bool = false

    public var deviceName: Bool = false

    public var fullScale: Bool = false

    public var motionThreshold: Bool = false

    public var axisData: Bool = false

    public var temperature: Bool = false

    public var rangingData: Bool = false

    public var battery: Bool = false

    public var txPower: Bool = false

    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    public override var readErrorMsg: String { "Read BXP-Button Content Error" }

    public override var configErrorMsg: String { "Config BXP-Button Content Error" }

    public override var readCmd: String { "075C" }

    public override var configCmd: String { "075C" }

    public override var readTaskID: MKSBSwiftTaskOperationID { .v2ReadGatewayBXPButtonContent }

    public override var configTaskID: MKSBSwiftTaskOperationID { .v2ConfigGatewayBXPButtonContent }

    public override var bitCount: Int { 18 }

    public override var configByteLen: Int { 3 }

    public override var errorDomain: String { "gatewayBXPButtonContentParams" }

    public override var bitList: [Bool] {
        get {
            [macAddress, rssi, timestamp, frameType, statusFlag, triggerCount,
             deviceID, firmwareType, deviceName, fullScale, motionThreshold, axisData,
             temperature, rangingData, battery, txPower, advertising, response]
        }
        set {
            guard newValue.count >= 18 else { return }
            macAddress = newValue[0]
            rssi = newValue[1]
            timestamp = newValue[2]
            frameType = newValue[3]
            statusFlag = newValue[4]
            triggerCount = newValue[5]
            deviceID = newValue[6]
            firmwareType = newValue[7]
            deviceName = newValue[8]
            fullScale = newValue[9]
            motionThreshold = newValue[10]
            axisData = newValue[11]
            temperature = newValue[12]
            rangingData = newValue[13]
            battery = newValue[14]
            txPower = newValue[15]
            advertising = newValue[16]
            response = newValue[17]
        }
    }
}
