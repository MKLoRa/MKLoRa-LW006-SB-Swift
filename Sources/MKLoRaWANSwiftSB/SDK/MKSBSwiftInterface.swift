//
//  MKSBSwiftInterface.swift
//  MKLoRaWANSwiftSB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// V1 协议接口（对应 OC `MKSBInterface`，CMD 占 1 字节）
public enum MKSBSwiftInterface {

    // MARK: - Private method

    private static func readData(with taskID: MKSBSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        // ed 00 CMD 00
        let commandString = "ed00" + cmdFlag + "00"
        MKSBSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_custom,
                                                         commandData: commandString,
                                                         successBlock: sucBlock,
                                                         failureBlock: failedBlock)
    }

    // MARK: - Device Service Information

    /// 读取产品型号
    public static func sb_readDeviceModel(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_deviceModel,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// 读取固件版本
    public static func sb_readFirmware(sucBlock: @escaping ([String: Any]) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_firmware,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// 读取硬件版本
    public static func sb_readHardware(sucBlock: @escaping ([String: Any]) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_hardware,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// 读取软件版本
    public static func sb_readSoftware(sucBlock: @escaping ([String: Any]) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_software,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    /// 读取厂商信息
    public static func sb_readManufacturer(sucBlock: @escaping ([String: Any]) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_manufacturer,
                                                             successBlock: sucBlock,
                                                             failureBlock: failedBlock)
    }

    // MARK: - System

    /// 读取时区
    public static func sb_readTimeZone(sucBlock: @escaping ([String: Any]) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimeZone, cmdFlag: "14", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 mac 地址
    public static func sb_readMacAddress(sucBlock: @escaping ([String: Any]) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMacAddress, cmdFlag: "15", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取自检故障原因
    public static func sb_readSelftestStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSelftestStatus, cmdFlag: "16", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取产测状态
    public static func sb_readPCBAStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPCBAStatus, cmdFlag: "17", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取电池电压
    public static func sb_readBatteryVoltage(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBatteryVoltage, cmdFlag: "19", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取工作模式
    public static func sb_readWorkMode(sucBlock: @escaping ([String: Any]) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readWorkMode, cmdFlag: "1b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取关机信息上报状态
    public static func sb_readShutdownPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readShutdownPayloadStatus, cmdFlag: "1c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取按键关机开关
    public static func sb_readOffByButton(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readOffByButton, cmdFlag: "1d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取低电触发心跳开关状态
    public static func sb_readLowPowerPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPayloadStatus, cmdFlag: "1e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取低电百分比
    public static func sb_readLowPowerPrompt(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPrompt, cmdFlag: "1f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取设备心跳间隔
    public static func sb_readHeartbeatInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readHeartbeatInterval, cmdFlag: "20", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取三轴唤醒条件
    public static func sb_readThreeAxisWakeupConditions(sucBlock: @escaping ([String: Any]) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisWakeupConditions, cmdFlag: "21", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动检测判断条件
    public static func sb_readThreeAxisMotionParameters(sucBlock: @escaping ([String: Any]) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readThreeAxisMotionParameters, cmdFlag: "22", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蜂鸣器声效选择
    public static func sb_readBuzzerSoundType(sucBlock: @escaping ([String: Any]) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBuzzerSoundType, cmdFlag: "23", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取马达震动强度
    public static func sb_readVibrationIntensity(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readVibrationIntensity, cmdFlag: "24", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取马达异常状态
    public static func sb_readMotorState(sucBlock: @escaping ([String: Any]) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotorState, cmdFlag: "25", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取指示灯开关状态
    public static func sb_readIndicatorSettings(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readIndicatorSettings, cmdFlag: "27", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取电池电量消耗信息
    public static func sb_readBatteryInformation(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBatteryInformation, cmdFlag: "28", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取充电自动开机开关
    public static func sb_readAutoPowerOn(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAutoPowerOn, cmdFlag: "2b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取硬件版本
    public static func sb_readHardwareType(sucBlock: @escaping ([String: Any]) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readHardwareType, cmdFlag: "2c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// 读取连接是否需要密码
    public static func sb_readConnectationNeedPassword(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readConnectationNeedPassword, cmdFlag: "30", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取连接密码
    public static func sb_readPassword(sucBlock: @escaping ([String: Any]) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPassword, cmdFlag: "31", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蓝牙广播超时时间
    public static func sb_readBroadcastTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBroadcastTimeout, cmdFlag: "32", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蓝牙 TX Power
    public static func sb_readTxPower(sucBlock: @escaping ([String: Any]) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTxPower, cmdFlag: "33", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取广播名称
    public static func sb_readDeviceName(sucBlock: @escaping ([String: Any]) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDeviceName, cmdFlag: "34", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取广播间隔
    public static func sb_readAdvInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAdvInterval, cmdFlag: "35", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// 读取待机模式定位策略
    public static func sb_readStandbyModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readStandbyModePositioningStrategy, cmdFlag: "3f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取定期模式定位策略
    public static func sb_readPeriodicModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                              failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPeriodicModePositioningStrategy, cmdFlag: "40", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取定期模式上报间隔
    public static func sb_readPeriodicModeReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPeriodicModeReportInterval, cmdFlag: "41", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取定时模式定位策略
    public static func sb_readTimingModePositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimingModePositioningStrategy, cmdFlag: "42", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取定时模式上报时间点
    public static func sb_readTimingModeReportingTimePoint(sucBlock: @escaping ([String: Any]) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readTimingModeReportingTimePoint, cmdFlag: "43", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动模式事件
    public static func sb_readMotionModeEvents(sucBlock: @escaping ([String: Any]) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeEvents, cmdFlag: "44", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动开始定位上报次数
    public static func sb_readMotionModeNumberOfFixOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeNumberOfFixOnStart, cmdFlag: "45", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动开始定位策略
    public static func sb_readMotionModePosStrategyOnStart(sucBlock: @escaping ([String: Any]) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyOnStart, cmdFlag: "46", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动中定位间隔
    public static func sb_readMotionModeReportIntervalInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeReportIntervalInTrip, cmdFlag: "47", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动中定位策略
    public static func sb_readMotionModePosStrategyInTrip(sucBlock: @escaping ([String: Any]) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyInTrip, cmdFlag: "48", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动结束判断时间
    public static func sb_readMotionModeTripEndTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeTripEndTimeout, cmdFlag: "49", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动结束定位次数
    public static func sb_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeNumberOfFixOnEnd, cmdFlag: "4a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动结束定位间隔
    public static func sb_readMotionModeReportIntervalOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeReportIntervalOnEnd, cmdFlag: "4b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动结束定位策略
    public static func sb_readMotionModePosStrategyOnEnd(sucBlock: @escaping ([String: Any]) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyOnEnd, cmdFlag: "4c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取静止状态下的定位策略
    public static func sb_readMotionModePosStrategyOnStationary(sucBlock: @escaping ([String: Any]) -> Void,
                                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModePosStrategyOnStationary, cmdFlag: "4d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取静止状态下的定位间隔
    public static func sb_readMotionModeReportIntervalOnStationary(sucBlock: @escaping ([String: Any]) -> Void,
                                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readMotionModeReportIntervalOnStationary, cmdFlag: "4e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 蓝牙扫描过滤参数

    /// 读取蓝牙扫描 PHY 选择
    public static func sb_readScanningPHYType(sucBlock: @escaping ([String: Any]) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(with: .readScanningPHYType, cmdFlag: "50", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 RSSI 过滤规则
    public static func sb_readRssiFilterValue(sucBlock: @escaping ([String: Any]) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(with: .readRssiFilterValue, cmdFlag: "51", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取广播内容过滤逻辑
    public static func sb_readFilterRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterRelationship, cmdFlag: "52", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取精准过滤 MAC 开关
    public static func sb_readFilterByMacPreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMacPreciseMatch, cmdFlag: "53", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取反向过滤 MAC 开关
    public static func sb_readFilterByMacReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByMacReverseFilter, cmdFlag: "54", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 MAC 过滤列表
    public static func sb_readFilterMACAddressList(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterMACAddressList, cmdFlag: "55", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取精准过滤 Adv Name 开关
    public static func sb_readFilterByAdvNamePreciseMatch(sucBlock: @escaping ([String: Any]) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByAdvNamePreciseMatch, cmdFlag: "56", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取反向过滤 Adv Name 开关
    public static func sb_readFilterByAdvNameReverseFilter(sucBlock: @escaping ([String: Any]) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByAdvNameReverseFilter, cmdFlag: "57", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Adv Name 过滤列表
    public static func sb_readFilterAdvNameList(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ee005800"
        MKSBSwiftCentralManager.shared.addTaskWithTaskID(.readFilterAdvNameList,
                                                         characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_custom,
                                                         commandData: commandString,
                                                         successBlock: { returnData in
            let advList = MKSBSwiftSDKDataAdopter.parseFilterAdvNameList((returnData["result"] as? [Data]) ?? [])
            sucBlock([
                "msg": "success",
                "code": "1",
                "result": [
                    "nameList": advList,
                ],
            ])
        }, failureBlock: failedBlock)
    }

    /// 读取过滤设备类型开关
    public static func sb_readFilterTypeStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterTypeStatus, cmdFlag: "59", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 iBeacon 类型过滤开关
    public static func sb_readFilterByBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconStatus, cmdFlag: "5a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 iBeacon 类型过滤的 Major 范围
    public static func sb_readFilterByBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconMajorRange, cmdFlag: "5b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 iBeacon 类型过滤的 Minor 范围
    public static func sb_readFilterByBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconMinorRange, cmdFlag: "5c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 iBeacon 类型过滤的 UUID
    public static func sb_readFilterByBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBeaconUUID, cmdFlag: "5d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 UID 类型过滤开关
    public static func sb_readFilterByUIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDStatus, cmdFlag: "5e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 UID 类型过滤的 Namespace ID
    public static func sb_readFilterByUIDNamespaceID(sucBlock: @escaping ([String: Any]) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDNamespaceID, cmdFlag: "5f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 UID 类型过滤的 Instance ID
    public static func sb_readFilterByUIDInstanceID(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByUIDInstanceID, cmdFlag: "60", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 URL 类型过滤开关
    public static func sb_readFilterByURLStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByURLStatus, cmdFlag: "61", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 URL 过滤的内容
    public static func sb_readFilterByURLContent(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByURLContent, cmdFlag: "62", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 TLM 过滤开关
    public static func sb_readFilterByTLMStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByTLMStatus, cmdFlag: "63", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 TLM 过滤类型
    public static func sb_readFilterByTLMVersion(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByTLMVersion, cmdFlag: "64", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-iBeacon 类型过滤开关
    public static func sb_readFilterByBXPBeaconStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconStatus, cmdFlag: "65", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-iBeacon 类型过滤的 Major 范围
    public static func sb_readFilterByBXPBeaconMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconMajorRange, cmdFlag: "66", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-iBeacon 类型过滤的 Minor 范围
    public static func sb_readFilterByBXPBeaconMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconMinorRange, cmdFlag: "67", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-iBeacon 类型过滤的 UUID
    public static func sb_readFilterByBXPBeaconUUID(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPBeaconUUID, cmdFlag: "68", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-Button 过滤条件开关
    public static func sb_readBXPButtonFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPButtonFilterStatus, cmdFlag: "6c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-Button 报警过滤开关
    public static func sb_readBXPButtonAlarmFilterStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBXPButtonAlarmFilterStatus, cmdFlag: "6d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-TagID 类型开关
    public static func sb_readFilterByBXPTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByBXPTagIDStatus, cmdFlag: "6e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-TagID 类型精准过滤 tagID 开关
    public static func sb_readPreciseMatchTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPreciseMatchTagIDStatus, cmdFlag: "6f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-TagID 类型反向过滤 tagID 开关
    public static func sb_readReverseFilterTagIDStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readReverseFilterTagIDStatus, cmdFlag: "70", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 BXP-TagID 过滤规则
    public static func sb_readFilterBXPTagIDList(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterBXPTagIDList, cmdFlag: "71", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 PIR 过滤开关
    public static func sb_readFilterByPirStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirStatus, cmdFlag: "72", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 PIR 设备过滤 sensor_detection_status
    public static func sb_readFilterByPirDetectionStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirDetectionStatus, cmdFlag: "73", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 PIR 设备过滤 sensor_sensitivity
    public static func sb_readFilterByPirSensorSensitivity(sucBlock: @escaping ([String: Any]) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirSensorSensitivity, cmdFlag: "74", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 PIR 设备过滤 door_status
    public static func sb_readFilterByPirDoorStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirDoorStatus, cmdFlag: "75", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 PIR 设备过滤 delay_response_status
    public static func sb_readFilterByPirDelayResponseStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirDelayResponseStatus, cmdFlag: "76", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 PIR 设备 Major 过滤范围
    public static func sb_readFilterByPirMajorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirMajorRange, cmdFlag: "77", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 PIR 设备 Minor 过滤范围
    public static func sb_readFilterByPirMinorRange(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByPirMinorRange, cmdFlag: "78", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Other 过滤条件开关
    public static func sb_readFilterByOtherStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherStatus, cmdFlag: "79", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Other 过滤条件的逻辑关系
    public static func sb_readFilterByOtherRelationship(sucBlock: @escaping ([String: Any]) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherRelationship, cmdFlag: "7a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Other 的过滤条件列表
    public static func sb_readFilterByOtherConditions(sucBlock: @escaping ([String: Any]) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(with: .readFilterByOtherConditions, cmdFlag: "7b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// 读取 WIFI 定位数据格式
    public static func sb_readWifiDataType(sucBlock: @escaping ([String: Any]) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readWifiDataType, cmdFlag: "7d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 WIFI 定位机制
    public static func sb_readWifiFixMechanism(sucBlock: @escaping ([String: Any]) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(with: .readWifiFixMechanism, cmdFlag: "7e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 WIFI 扫描超时时间
    public static func sb_readWifiPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readWifiPositioningTimeout, cmdFlag: "7f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 WIFI 定位成功 BSSID 数量
    public static func sb_readWifiNumberOfBSSID(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readWifiNumberOfBSSID, cmdFlag: "80", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蓝牙定位机制选择
    public static func sb_readBluetoothFixMechanism(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBluetoothFixMechanism, cmdFlag: "81", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蓝牙定位超时时间
    public static func sb_readBlePositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBlePositioningTimeout, cmdFlag: "82", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蓝牙定位成功 MAC 数量
    public static func sb_readBlePositioningNumberOfMac(sucBlock: @escaping ([String: Any]) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readBlePositioningNumberOfMac, cmdFlag: "83", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS 选择
    public static func sb_readGPSPositioning(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGPSPositioning, cmdFlag: "84", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS 极限上传模式
    public static func sb_readLCGpsExtrmeModeStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLCGpsExtrmeModeStatus, cmdFlag: "85", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS 定位超时时间(L76C)
    public static func sb_readLCPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLCPositioningTimeout, cmdFlag: "86", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS PDOP(L76C)
    public static func sb_readLCPDOP(sucBlock: @escaping ([String: Any]) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLCPDOP, cmdFlag: "87", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS 定位数据格式(LR1110)
    public static func sb_readLRGPSDataType(sucBlock: @escaping ([String: Any]) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLRGPSDataType, cmdFlag: "88", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS 定位超时时间(LR1110)
    public static func sb_readLRPositioningTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLRPositioningTimeout, cmdFlag: "89", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS 搜星数量(LR1110)
    public static func sb_readLRStatelliteThreshold(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLRStatelliteThreshold, cmdFlag: "8a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取定位系统(LR1110)
    public static func sb_readLRPositioningSystem(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLRPositioningSystem, cmdFlag: "8b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取定位方式选择(LR1110)
    public static func sb_readLRAutonomousAiding(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLRAutonomousAiding, cmdFlag: "8c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取辅助定位经纬度(LR1110)
    public static func sb_readLRLatitudeLongitude(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLRLatitudeLongitude, cmdFlag: "8d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取星历开始更新事件开关(LR1110)
    public static func sb_readLRNotifyOnEphemerisStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLRNotifyOnEphemerisStatus, cmdFlag: "8e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取离线定位功能开关状态
    public static func sb_readOfflineFixStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(with: .readOfflineFixStatus, cmdFlag: "8f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 设备 LoRa 参数

    /// 读取 LoRaWAN 网络状态
    public static func sb_readLorawanNetworkStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNetworkStatus, cmdFlag: "90", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN 频段
    public static func sb_readLorawanRegion(sucBlock: @escaping ([String: Any]) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanRegion, cmdFlag: "91", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN 入网类型
    public static func sb_readLorawanModem(sucBlock: @escaping ([String: Any]) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanModem, cmdFlag: "92", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN DEVEUI
    public static func sb_readLorawanDEVEUI(sucBlock: @escaping ([String: Any]) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDEVEUI, cmdFlag: "93", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN APPEUI
    public static func sb_readLorawanAPPEUI(sucBlock: @escaping ([String: Any]) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPEUI, cmdFlag: "94", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN APPKEY
    public static func sb_readLorawanAPPKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPKEY, cmdFlag: "95", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN DEVADDR
    public static func sb_readLorawanDEVADDR(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDEVADDR, cmdFlag: "96", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN APPSKEY
    public static func sb_readLorawanAPPSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanAPPSKEY, cmdFlag: "97", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN NWKSKEY
    public static func sb_readLorawanNWKSKEY(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNWKSKEY, cmdFlag: "98", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN CH
    public static func sb_readLorawanCH(sucBlock: @escaping ([String: Any]) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanCH, cmdFlag: "99", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN DR
    public static func sb_readLorawanDR(sucBlock: @escaping ([String: Any]) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDR, cmdFlag: "9a", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LoRaWAN 数据发送策略
    public static func sb_readLorawanUplinkStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanUplinkStrategy, cmdFlag: "9b", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 dutycycle
    public static func sb_readLorawanDutyCycleStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDutyCycleStatus, cmdFlag: "9c", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 ADR_ACK_LIMIT
    public static func sb_readLorawanADRACKLimit(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanADRACKLimit, cmdFlag: "9d", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 ADR_ACK_DELAY
    public static func sb_readLorawanADRACKDelay(sucBlock: @escaping ([String: Any]) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanADRACKDelay, cmdFlag: "9e", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取同步时间同步间隔
    public static func sb_readLorawanTimeSyncInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanDevTimeSyncInterval, cmdFlag: "9f", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取网络确认间隔
    public static func sb_readLorawanNetworkCheckInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLorawanNetworkCheckInterval, cmdFlag: "a0", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取设备信息包上行配置
    public static func sb_readDeviceInfoPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDeviceInfoPayloadData, cmdFlag: "a1", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取心跳数据包上行配置
    public static func sb_readHeartbeatPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readHeartbeatPayloadData, cmdFlag: "a2", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取低电状态数据包上行配置
    public static func sb_readLowPowerPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(with: .readLowPowerPayloadData, cmdFlag: "a3", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取事件信息包上行配置
    public static func sb_readEventPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(with: .readEventPayloadData, cmdFlag: "a4", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 GPS 极限定位数据包上行配置
    public static func sb_readGPSLimitPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(with: .readGPSLimitPayloadData, cmdFlag: "a5", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取定位数据包上行配置
    public static func sb_readPositioningPayloadData(sucBlock: @escaping ([String: Any]) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readPositioningPayloadData, cmdFlag: "a6", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 辅助功能

    /// 读取下行请求定位策略
    public static func sb_readDownlinkPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readDownlinkPositioningStrategy, cmdFlag: "b0", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取闲置功能使能
    public static func sb_readManDownDetection(sucBlock: @escaping ([String: Any]) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetection, cmdFlag: "b1", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 ManDown 定位策略
    public static func sb_readManDownPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownPositioningStrategy, cmdFlag: "b2", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 ManDown 检测超时时间
    public static func sb_readManDownDetectionTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownDetectionTimeout, cmdFlag: "b3", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 ManDown 定位数据上报间隔
    public static func sb_readManDownReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readManDownReportInterval, cmdFlag: "b4", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取报警类型选择
    public static func sb_readAlarmType(sucBlock: @escaping ([String: Any]) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAlarmType, cmdFlag: "b5", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取退出报警按键时长
    public static func sb_readExitAlarmTypeTime(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(with: .readExitAlarmTypeTime, cmdFlag: "b6", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Alert 报警触发按键模式
    public static func sb_readAlertAlarmTriggerMode(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAlertAlarmTriggerMode, cmdFlag: "b7", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Alert 报警定位策略
    public static func sb_readAlertAlarmPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAlertAlarmPositioningStrategy, cmdFlag: "b8", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 Alert 报警事件通知
    public static func sb_readAlertAlarmNotifyStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readAlertAlarmNotifyStatus, cmdFlag: "b9", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 SOS 报警触发按键模式
    public static func sb_readSosAlarmTriggerMode(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSosAlarmTriggerMode, cmdFlag: "ba", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 SOS 报警定位策略
    public static func sb_readSosAlarmPositioningStrategy(sucBlock: @escaping ([String: Any]) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSosAlarmPositioningStrategy, cmdFlag: "bb", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 SOS 报警数据上报间隔
    public static func sb_readSosAlarmReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSosAlarmReportInterval, cmdFlag: "bc", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 SOS 报警事件通知
    public static func sb_readSosAlarmNotifyStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(with: .readSosAlarmNotifyStatus, cmdFlag: "bd", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 室外定位参数

    /// 读取室外蓝牙定位上报间隔
    public static func sb_readOutdoorBLEReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readOutdoorBLEReportInterval, cmdFlag: "d0", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取室外 GPS 定位上报间隔
    public static func sb_readOutdoorGPSReportInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(with: .readOutdoorGPSReportInterval, cmdFlag: "d1", sucBlock: sucBlock, failedBlock: failedBlock)
    }
}
