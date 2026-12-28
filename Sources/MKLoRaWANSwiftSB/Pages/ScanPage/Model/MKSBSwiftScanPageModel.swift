//
//  MKSBSwiftScanPageModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation
@preconcurrency import CoreBluetooth

/// 扫描到的设备模型（对应 OC `MKSBScanPageModel`）
public class MKSBSwiftScanPageModel: NSObject {

    /// 当前 model 所在的 row
    public var index: Int = 0

    public var rssi: Int = 0

    public var peripheral: CBPeripheral?

    public var deviceName: String = ""

    /// 设备类型 @"00":LR1110    @"01":L76
    public var deviceType: String = ""

    /// 设备蓝牙协议版本，1:V1(CMD 占 1 字节)  2:V2(CMD 占 2 字节)
    public var protocolVersion: Int = 0

    public var macAddress: String = ""

    /// 电池电量百分比
    public var battery: String = ""

    /// 电压，0.001v
    public var voltage: String = ""

    /// 是否需要密码连接
    public var needPassword: Bool = false

    /// 是否可连接
    public var connectable: Bool = false

    /// 硬件是否有 L76K 模块
    public var hardModule: Bool = false

    public var txPower: Int = 0

    /// cell 上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    /// 扫描到的设备字典转 model（对应 OC `mk_modelWithJSON:`）
    public class func mk_modelWithJSON(_ dictionary: [String: Any]) -> MKSBSwiftScanPageModel {
        let dataModel = MKSBSwiftScanPageModel()
        dataModel.rssi = MKSBSwiftValue.int(dictionary["rssi"])
        dataModel.peripheral = dictionary["peripheral"] as? CBPeripheral
        dataModel.deviceName = MKSBSwiftValue.string(dictionary["deviceName"])
        dataModel.deviceType = MKSBSwiftValue.string(dictionary["deviceType"])
        dataModel.protocolVersion = MKSBSwiftValue.int(dictionary["protocolVersion"])
        dataModel.macAddress = MKSBSwiftValue.string(dictionary["macAddress"])
        dataModel.battery = MKSBSwiftValue.string(dictionary["battery"])
        dataModel.voltage = MKSBSwiftValue.string(dictionary["voltage"])
        dataModel.needPassword = MKSBSwiftValue.bool(dictionary["needPassword"])
        dataModel.connectable = MKSBSwiftValue.bool(dictionary["connectable"])
        dataModel.hardModule = MKSBSwiftValue.bool(dictionary["hardModule"])
        dataModel.txPower = MKSBSwiftValue.int(dictionary["txPower"])
        return dataModel
    }
}
