//
//  MKSBSwiftInterface+Config.swift
//  MKLoRaWANSwiftSB
//
//  V1 协议配置接口（对应 OC `MKSBInterface (MKSBConfig)`，CMD 占 1 字节）
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

public extension MKSBSwiftInterface {

    // MARK: - Private method

    private static var maxDataLen: Int { 100 }

    private static func configData(withTaskID taskID: MKSBSwiftTaskOperationID,
                                   data: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_custom,
                                                         commandData: data,
                                                         successBlock: { returnDic in
            let success = ((returnDic["result"] as? [String: Any])?["success"] as? Bool) ?? false
            if !success {
                MKSBSwiftCentralManager.shared.operationFailed(MKSBSwiftError.operation("Set params error"), block: failedBlock)
                return
            }
            sucBlock()
        }, failureBlock: failedBlock)
    }

    private static func paramsError(_ failedBlock: @escaping (Error) -> Void) {
        failedBlock(MKSBSwiftError.operation("Params error"))
    }

    // MARK: - System

    /// 关机
    static func sb_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        // ed 01 10 00
        configData(withTaskID: .powerOff, data: "ed011000", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置设备重新入网
    static func sb_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice, data: "ed011100", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 设备恢复出厂设置
    static func sb_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset, data: "ed011200", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置时间戳
    static func sb_configDeviceTime(_ timestamp: UInt32,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        configData(withTaskID: .configDeviceTime, data: "ed011304" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置时区，-24~28
    static func sb_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard timeZone >= -24, timeZone <= 28 else {
            paramsError(failedBlock)
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        configData(withTaskID: .configTimeZone, data: "ed011401" + zoneString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置工作模式
    static func sb_configWorkMode(_ deviceMode: MKSBSwiftDeviceMode,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchDeviceModeValue(deviceMode)
        configData(withTaskID: .configWorkMode, data: "ed011b01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置关机信息上报状态
    static func sb_configShutdownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed011c0101" : "ed011c0100"
        configData(withTaskID: .configShutdownPayloadStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置按键关机开关状态
    static func sb_configOFFByButton(_ isOn: Bool,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed011d0101" : "ed011d0100"
        configData(withTaskID: .configOFFByButton, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置低电触发心跳开关状态
    static func sb_configLowPowerPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed011e0101" : "ed011e0100"
        configData(withTaskID: .configLowPowerPayloadStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置低电百分比
    static func sb_configLowPowerPrompt(_ prompt: MKSBSwiftLowPowerPrompt,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed011f01" + MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt.rawValue), byteLen: 1)
        configData(withTaskID: .configLowPowerPrompt, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置设备心跳间隔
    static func sb_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 14400 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configHeartbeatInterval, data: "ed012002" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置三轴唤醒条件
    static func sb_configThreeAxisWakeupConditions(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        guard threshold >= 1, threshold <= 20, duration >= 1, duration <= 10 else {
            paramsError(failedBlock)
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .configThreeAxisWakeupConditions, data: "ed012102" + thresholdString + durationString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动检测判断
    static func sb_configThreeAxisMotionParameters(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        guard threshold >= 10, threshold <= 250, duration >= 1, duration <= 50 else {
            paramsError(failedBlock)
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .configThreeAxisMotionParameters, data: "ed012202" + thresholdString + durationString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蜂鸣器声效选择
    static func sb_configBuzzerSoundType(_ type: MKSBSwiftBuzzerSoundType,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        configData(withTaskID: .configBuzzerSoundType, data: "ed012301" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置马达震动强度
    static func sb_configVibrationIntensity(_ intensity: MKSBSwiftVibrationIntensity,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var value = 0
        if intensity == .low {
            value = 10
        } else if intensity == .medium {
            value = 50
        } else if intensity == .high {
            value = 80
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        configData(withTaskID: .configVibrationIntensity, data: "ed012401" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 清除马达异常状态
    static func sb_resetMotorState(sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .resetMotorState, data: "ed012600", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置指示灯开关状态
    static func sb_configIndicatorSettings(_ `protocol`: MKSBSwiftIndicatorSettingsProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.parseIndicatorSettingsCommand(`protocol`)
        guard !value.isEmpty else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configIndicatorSettings, data: "ed012702" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 清除电池电量数据
    static func sb_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset, data: "ed012900", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置充电自动开机开关
    static func sb_configAutoPowerOn(_ isOn: Bool,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed012b0101" : "ed012b0100"
        configData(withTaskID: .configAutoPowerOn, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 蓝牙相关参数

    /// 配置是否需要连接密码
    static func sb_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = need ? "ed01300101" : "ed01300100"
        configData(withTaskID: .configNeedPassword, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置连接密码，8 位 ascii 码
    static func sb_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard !password.isEmpty, password.count == 8 else {
            paramsError(failedBlock)
            return
        }
        var commandData = ""
        for char in password.utf16 {
            commandData += String(format: "%1lx", UInt(char))
        }
        configData(withTaskID: .configPassword, data: "ed013108" + commandData, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙广播超时时间
    static func sb_configBroadcastTimeout(_ timeout: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        guard timeout >= 1, timeout <= 60 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configBroadcastTimeout, data: "ed013201" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙 TX Power
    static func sb_configTxPower(_ txPower: MKSBSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed013301" + MKSBSwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙广播名称
    static func sb_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        guard deviceName.count <= 16 else {
            paramsError(failedBlock)
            return
        }
        var tempString = ""
        for char in deviceName.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        var lenString = String(format: "%1lx", deviceName.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        configData(withTaskID: .configDeviceName, data: "ed0134" + lenString + tempString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙广播间隔
    static func sb_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 100 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configAdvInterval, data: "ed013501" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// 配置待机模式定位策略
    static func sb_configStandbyModePositioningStrategy(_ strategy: MKSBSwiftPositioningStrategy,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configStandbyModePositioningStrategy, data: "ed013f01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置定期模式定位策略
    static func sb_configPeriodicModePositioningStrategy(_ strategy: MKSBSwiftPositioningStrategy,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configPeriodicModePositioningStrategy, data: "ed014001" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置定期模式上报间隔
    static func sb_configPeriodicModeReportInterval(_ interval: Int64,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 14400 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configPeriodicModeReportInterval, data: "ed014102" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置定时模式定位策略
    static func sb_configTimingModePositioningStrategy(_ strategy: MKSBSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configTimingModePositioningStrategy, data: "ed014201" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置定时模式时间点
    static func sb_configTimingModeReportingTimePoint(_ dataList: [MKSBSwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let dataString = MKSBSwiftSDKDataAdopter.fetchTimingModeReportingTimePoint(dataList)
        guard !dataString.isEmpty else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configTimingModeReportingTimePoint, data: "ed0143" + dataString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动模式事件
    static func sb_configMotionModeEvents(_ `protocol`: MKSBSwiftMotionModeEventsProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let notifyEventOnStartValue = `protocol`.notifyEventOnStart ? "1" : "0"
        let fixOnStartValue = `protocol`.fixOnStart ? "1" : "0"
        let notifyEventInTripValue = `protocol`.notifyEventInTrip ? "1" : "0"
        let fixInTripValue = `protocol`.fixInTrip ? "1" : "0"
        let notifyEventOnEndValue = `protocol`.notifyEventOnEnd ? "1" : "0"
        let fixOnEndValue = `protocol`.fixOnEnd ? "1" : "0"
        let fixOnStationaryState = `protocol`.fixOnStationaryState ? "1" : "0"
        let resultValue = "0" + fixOnStationaryState + fixOnEndValue + notifyEventOnEndValue + fixInTripValue + notifyEventInTripValue + fixOnStartValue + notifyEventOnStartValue
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        configData(withTaskID: .configMotionModeEvents, data: "ed014401" + cmdValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动开始定位上报次数
    static func sb_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        guard number >= 1, number <= 255 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configMotionModeNumberOfFixOnStart, data: "ed014501" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动开始定位策略
    static func sb_configMotionModePosStrategyOnStart(_ strategy: MKSBSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyOnStart, data: "ed014601" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动中定位间隔
    static func sb_configMotionModeReportIntervalInTrip(_ interval: Int64,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        guard interval >= 10, interval <= 86400 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        configData(withTaskID: .configMotionModeReportIntervalInTrip, data: "ed014704" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动中定位策略
    static func sb_configMotionModePosStrategyInTrip(_ strategy: MKSBSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyInTrip, data: "ed014801" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动结束判断时间
    static func sb_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        guard time >= 3, time <= 180 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        configData(withTaskID: .configMotionModeTripEndTimeout, data: "ed014901" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动结束定位次数
    static func sb_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        guard number >= 1, number <= 255 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd, data: "ed014a01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动结束定位间隔
    static func sb_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        guard interval >= 10, interval <= 300 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configMotionModeReportIntervalOnEnd, data: "ed014b02" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动结束定位策略
    static func sb_configMotionModePosStrategyOnEnd(_ strategy: MKSBSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyOnEnd, data: "ed014c01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置静止状态下的定位策略
    static func sb_configMotionModePosStrategyOnStationary(_ strategy: MKSBSwiftPositioningStrategy,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configMotionModePosStrategyOnStationary, data: "ed014d01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置静止状态下的定位间隔
    static func sb_configMotionModeReportIntervalOnStationary(_ interval: Int,
                                                              sucBlock: @escaping () -> Void,
                                                              failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 14400 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configMotionModeReportIntervalOnStationary, data: "ed014e02" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 蓝牙扫描过滤参数

    /// 配置蓝牙扫描 PHY 选择
    static func sb_configScanningPHYType(_ mode: MKSBSwiftPHYMode,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let type = MKSBSwiftSDKDataAdopter.fetchPHYTypeString(mode)
        configData(withTaskID: .configScanningPHYType, data: "ed015001" + type, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 rssi 过滤规则
    static func sb_configRssiFilterValue(_ rssi: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        guard rssi >= -127, rssi <= 0 else {
            paramsError(failedBlock)
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        configData(withTaskID: .configRssiFilterValue, data: "ed015101" + rssiValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置广播内容过滤逻辑
    static func sb_configFilterRelationship(_ relationship: MKSBSwiftFilterRelationship,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterRelationship, data: "ed015201" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置精准过滤 MAC 开关
    static func sb_configFilterByMacPreciseMatch(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01530101" : "ed01530100"
        configData(withTaskID: .configFilterByMacPreciseMatch, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置反向过滤 MAC 开关
    static func sb_configFilterByMacReverseFilter(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01540101" : "ed01540100"
        configData(withTaskID: .configFilterByMacReverseFilter, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 MAC 过滤规则
    static func sb_configFilterMACAddressList(_ macList: [String],
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard macList.count <= 10 else {
            paramsError(failedBlock)
            return
        }
        var macString = ""
        for mac in macList {
            guard !mac.isEmpty, mac.count % 2 == 0, mac.count <= 12,
                  MKSwiftBleSDKAdopter.checkHexCharacter(mac) else {
                paramsError(failedBlock)
                return
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mac.count / 2), byteLen: 1)
            macString += (tempLen + mac)
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(macString.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterMACAddressList, data: "ed0155" + dataLen + macString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置精准过滤 Adv Name 开关
    static func sb_configFilterByAdvNamePreciseMatch(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01560101" : "ed01560100"
        configData(withTaskID: .configFilterByAdvNamePreciseMatch, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置反向过滤 Adv Name 开关
    static func sb_configFilterByAdvNameReverseFilter(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01570101" : "ed01570100"
        configData(withTaskID: .configFilterByAdvNameReverseFilter, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Adv Name 过滤规则（分帧发送）
    static func sb_configFilterAdvNameList(_ nameList: [String],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard nameList.count <= 10 else {
            paramsError(failedBlock)
            return
        }
        if nameList.isEmpty {
            // 无列表
            configData(withTaskID: .configFilterAdvNameList, data: "ee0158010000", sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        var nameString = ""
        for name in nameList {
            guard !name.isEmpty, name.count <= 20, MKSwiftBleSDKAdopter.asciiString(name) else {
                paramsError(failedBlock)
                return
            }
            var nameAscii = ""
            for char in name.utf16 {
                nameAscii += String(format: "%1lx", UInt(char))
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(nameAscii.count / 2), byteLen: 1)
            nameString += (tempLen + nameAscii)
        }
        let totalLen = nameString.count / 2
        var totalNum = totalLen / maxDataLen
        if totalLen % maxDataLen != 0 {
            totalNum += 1
        }
        var commandList: [String] = []
        for i in 0..<totalNum {
            if i == totalNum - 1 {
                // 最后一帧
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                commandList.append(String(nameString[start...]))
            } else {
                let start = nameString.index(nameString.startIndex, offsetBy: i * 2 * maxDataLen)
                let end = nameString.index(start, offsetBy: 2 * maxDataLen)
                commandList.append(String(nameString[start..<end]))
            }
        }
        let totalNumberHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalNum), byteLen: 1)

        let dataQueue = DispatchQueue(label: "filterNameListQueue")
        let timer = DispatchSource.makeTimerSource(queue: dataQueue)
        nonisolated(unsafe) var commandIndex = 0
        timer.schedule(deadline: .now(), repeating: .milliseconds(50))
        timer.setEventHandler {
            if commandIndex >= commandList.count {
                // 停止
                timer.cancel()
                let operation = MKSBSwiftOperation(operationID: .configFilterAdvNameList, commandBlock: {
                }, completeBlock: { _, returnData in
                    let resultDic = returnData as? [String: Any]
                    let success = (resultDic?["success"] as? Bool) ?? false
                    if !success {
                        MKSBSwiftCentralManager.shared.operationFailed(MKSBSwiftError.operation("Set params error"),
                                                                      block: failedBlock)
                        return
                    }
                    MKSBSwiftCentralManager.shared.dispatchMainSafe {
                        sucBlock()
                    }
                })
                MKSBSwiftCentralManager.shared.addOperation(operation)
                return
            }
            let tempCommandString = commandList[commandIndex]
            let indexHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(commandIndex), byteLen: 1)
            let totalLenHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tempCommandString.count / 2), byteLen: 1)
            let commandString = "ee0158" + totalNumberHex + indexHex + totalLenHex + tempCommandString
            MKSBSwiftCentralManager.shared.saveToLogData(commandString, appToDevice: true)
            guard let characteristic = MKSBSwiftCentralManager.shared.peripheral()?.sb_custom else {
                return
            }
            MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandString,
                                                                     characteristic: characteristic,
                                                                     type: .withResponse)
            commandIndex += 1
        }
        timer.resume()
    }

    /// 配置 iBeacon 类型过滤开关
    static func sb_configFilterByBeaconStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed015a0101" : "ed015a0100"
        configData(withTaskID: .configFilterByBeaconStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 iBeacon 类型过滤的 Major 范围
    static func sb_configFilterByBeaconMajorMinValue(_ minValue: Int,
                                                     maxValue: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        guard minValue >= 0, minValue <= 65535, maxValue >= minValue, maxValue <= 65535 else {
            paramsError(failedBlock)
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBeaconMajor, data: "ed015b04" + minString + maxString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 iBeacon 类型过滤的 Minor 范围
    static func sb_configFilterByBeaconMinorMinValue(_ minValue: Int,
                                                     maxValue: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        guard minValue >= 0, minValue <= 65535, maxValue >= minValue, maxValue <= 65535 else {
            paramsError(failedBlock)
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBeaconMinor, data: "ed015c04" + minString + maxString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 iBeacon 类型过滤的 UUID
    static func sb_configFilterByBeaconUUID(_ uuid: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard uuid.count <= 32 else {
            paramsError(failedBlock)
            return
        }
        if !uuid.isEmpty {
            guard MKSwiftBleSDKAdopter.checkHexCharacter(uuid), uuid.count % 2 == 0 else {
                paramsError(failedBlock)
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByBeaconUUID, data: "ed015d" + lenString + uuid, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 UID 类型过滤的开关状态
    static func sb_configFilterByUIDStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed015e0101" : "ed015e0100"
        configData(withTaskID: .configFilterByUIDStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 UID 类型过滤的 Namespace ID
    static func sb_configFilterByUIDNamespaceID(_ namespaceID: String,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        guard namespaceID.count <= 20 else {
            paramsError(failedBlock)
            return
        }
        if !namespaceID.isEmpty {
            guard MKSwiftBleSDKAdopter.checkHexCharacter(namespaceID), namespaceID.count % 2 == 0 else {
                paramsError(failedBlock)
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(namespaceID.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByUIDNamespaceID, data: "ed015f" + lenString + namespaceID, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 UID 类型过滤的 Instance ID
    static func sb_configFilterByUIDInstanceID(_ instanceID: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        guard instanceID.count <= 12 else {
            paramsError(failedBlock)
            return
        }
        if !instanceID.isEmpty {
            guard MKSwiftBleSDKAdopter.checkHexCharacter(instanceID), instanceID.count % 2 == 0 else {
                paramsError(failedBlock)
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(instanceID.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByUIDInstanceID, data: "ed0160" + lenString + instanceID, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 URL 类型过滤的开关状态
    static func sb_configFilterByURLStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01610101" : "ed01610100"
        configData(withTaskID: .configFilterByURLStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 URL 类型过滤的内容
    static func sb_configFilterByURLContent(_ content: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard content.count <= 100, MKSwiftBleSDKAdopter.asciiString(content) else {
            paramsError(failedBlock)
            return
        }
        if content.isEmpty {
            configData(withTaskID: .configFilterByURLContent, data: "ed016200", sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        var tempString = ""
        for char in content.utf16 {
            tempString += String(format: "%1lx", UInt(char))
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count), byteLen: 1)
        configData(withTaskID: .configFilterByURLContent, data: "ed0162" + lenString + tempString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 TLM 过滤开关
    static func sb_configFilterByTLMStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01630101" : "ed01630100"
        configData(withTaskID: .configFilterByTLMStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 TLM 过滤数据类型
    static func sb_configFilterByTLMVersion(_ version: MKSBSwiftFilterByTLMVersion,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        var versionString = "00"
        if version == .version0 {
            versionString = "01"
        } else if version == .version1 {
            versionString = "02"
        }
        configData(withTaskID: .configFilterByTLMVersion, data: "ed016401" + versionString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤开关
    static func sb_configFilterByBXPBeaconStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01650101" : "ed01650100"
        configData(withTaskID: .configFilterByBXPBeaconStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤的 Major 范围
    static func sb_configFilterByBXPBeaconMajorMinValue(_ minValue: Int,
                                                        maxValue: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        guard minValue >= 0, minValue <= 65535, maxValue >= minValue, maxValue <= 65535 else {
            paramsError(failedBlock)
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBXPBeaconMajor, data: "ed016604" + minString + maxString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤的 Minor 范围
    static func sb_configFilterByBXPBeaconMinorMinValue(_ minValue: Int,
                                                        maxValue: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        guard minValue >= 0, minValue <= 65535, maxValue >= minValue, maxValue <= 65535 else {
            paramsError(failedBlock)
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByBXPBeaconMinor, data: "ed016704" + minString + maxString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-iBeacon 类型过滤的 UUID
    static func sb_configFilterByBXPBeaconUUID(_ uuid: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        guard uuid.count <= 32 else {
            paramsError(failedBlock)
            return
        }
        if !uuid.isEmpty {
            guard MKSwiftBleSDKAdopter.checkHexCharacter(uuid), uuid.count % 2 == 0 else {
                paramsError(failedBlock)
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByBXPBeaconUUID, data: "ed0168" + lenString + uuid, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-DeviceInfo 过滤开关
    static func sb_configFilterByBXPDeviceInfoStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01690101" : "ed01690100"
        configData(withTaskID: .configFilterByBXPDeviceInfoStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BeaconX Pro-ACC 设备过滤开关
    static func sb_configBXPAccFilterStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed016a0101" : "ed016a0100"
        configData(withTaskID: .configBXPAccFilterStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BeaconX Pro-TH 设备过滤开关
    static func sb_configBXPTHFilterStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed016b0101" : "ed016b0100"
        configData(withTaskID: .configBXPTHFilterStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-Button 过滤开关
    static func sb_configFilterByBXPButtonStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed016c0101" : "ed016c0100"
        configData(withTaskID: .configFilterByBXPButtonStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-Button 类型过滤内容
    static func sb_configFilterByBXPButtonAlarmStatus(_ singlePress: Bool,
                                                      doublePress: Bool,
                                                      longPress: Bool,
                                                      abnormalInactivity: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed016d04" + (singlePress ? "01" : "00") + (doublePress ? "01" : "00")
            + (longPress ? "01" : "00") + (abnormalInactivity ? "01" : "00")
        configData(withTaskID: .configFilterByBXPButtonAlarmStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-TagID 类型过滤开关
    static func sb_configFilterByBXPTagIDStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed016e0101" : "ed016e0100"
        configData(withTaskID: .configFilterByBXPTagIDStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-TagID 类型精准过滤 Tag-ID 开关
    static func sb_configPreciseMatchTagIDStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed016f0101" : "ed016f0100"
        configData(withTaskID: .configPreciseMatchTagIDStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-TagID 类型反向过滤 Tag-ID 开关
    static func sb_configReverseFilterTagIDStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01700101" : "ed01700100"
        configData(withTaskID: .configReverseFilterTagIDStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 BXP-TagID 过滤规则
    static func sb_configFilterBXPTagIDList(_ tagIDList: [String],
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard tagIDList.count <= 10 else {
            paramsError(failedBlock)
            return
        }
        var tagIDString = ""
        for tagID in tagIDList {
            guard !tagID.isEmpty, tagID.count % 2 == 0, tagID.count <= 12,
                  MKSwiftBleSDKAdopter.checkHexCharacter(tagID) else {
                paramsError(failedBlock)
                return
            }
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagID.count / 2), byteLen: 1)
            tagIDString += (tempLen + tagID)
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagIDString.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterBXPTagIDList, data: "ed0171" + dataLen + tagIDString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤开关
    static func sb_configFilterByPirStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01720101" : "ed01720100"
        configData(withTaskID: .configFilterByPirStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 sensor_detection_status
    static func sb_configFilterByPirDetectionStatus(_ status: MKSBSwiftDetectionStatus,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirDetectionStatus, data: "ed017301" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 sensor_sensitivity
    static func sb_configFilterByPirSensorSensitivity(_ sensitivity: MKSBSwiftSensorSensitivity,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(sensitivity.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirSensorSensitivity, data: "ed017401" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 door_status
    static func sb_configFilterByPirDoorStatus(_ status: MKSBSwiftDoorStatus,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirDoorStatus, data: "ed017501" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PIR 设备过滤 delay_response_status
    static func sb_configFilterByPirDelayResponseStatus(_ status: MKSBSwiftDelayResponseStatus,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        configData(withTaskID: .configFilterByPirDelayResponseStatus, data: "ed017601" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PIR 设备 Major 过滤范围
    static func sb_configFilterByPirMajorMinValue(_ minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        guard minValue >= 0, minValue <= 65535, maxValue >= minValue, maxValue <= 65535 else {
            paramsError(failedBlock)
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByPirMajor, data: "ed017704" + minString + maxString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PIR 设备 Minor 过滤范围
    static func sb_configFilterByPirMinorMinValue(_ minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        guard minValue >= 0, minValue <= 65535, maxValue >= minValue, maxValue <= 65535 else {
            paramsError(failedBlock)
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        configData(withTaskID: .configFilterByPirMinor, data: "ed017804" + minString + maxString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Other 过滤关系开关
    static func sb_configFilterByOtherStatus(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01790101" : "ed01790100"
        configData(withTaskID: .configFilterByOtherStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Other 过滤条件逻辑关系
    static func sb_configFilterByOtherRelationship(_ relationship: MKSBSwiftFilterByOther,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let type = MKSBSwiftSDKDataAdopter.parseOtherRelationshipToCmd(relationship)
        configData(withTaskID: .configFilterByOtherRelationship, data: "ed017a01" + type, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Other 过滤条件列表
    static func sb_configFilterByOtherConditions(_ conditions: [MKSBSwiftBLEFilterRawDataProtocol],
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        guard conditions.count <= 3 else {
            paramsError(failedBlock)
            return
        }
        var dataContent = ""
        for `protocol` in conditions {
            guard MKSBSwiftSDKDataAdopter.isConfirmRawFilterProtocol(`protocol`) else {
                paramsError(failedBlock)
                return
            }
            let start = MKSwiftBleSDKAdopter.fetchHexValue(UInt(`protocol`.minIndex), byteLen: 1)
            let end = MKSwiftBleSDKAdopter.fetchHexValue(UInt(`protocol`.maxIndex), byteLen: 1)
            let content = `protocol`.dataType + start + end + `protocol`.rawData
            let tempLenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.count / 2), byteLen: 1)
            dataContent += (tempLenString + content)
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataContent.count / 2), byteLen: 1)
        configData(withTaskID: .configFilterByOtherConditions, data: "ed017b" + lenString + dataContent, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// 配置 WIFI 定位数据格式
    static func sb_configWifiDataType(_ dataType: MKSBSwiftDataFormat,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let type = MKSBSwiftSDKDataAdopter.fetchDataFormatString(dataType)
        configData(withTaskID: .configWifiDataType, data: "ed017d01" + type, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 wifi 定位机制
    static func sb_configWifiFixMechanism(_ mechanism: MKSBSwiftWifiFixMechanism,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let type = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mechanism.rawValue), byteLen: 1)
        configData(withTaskID: .configWifiFixMechanism, data: "ed017e01" + type, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 WIFI 扫描超时时间
    static func sb_configWifiPositioningTimeout(_ interval: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 10 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configWifiPositioningTimeout, data: "ed017f01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 WIFI 定位成功 BSSID 数量
    static func sb_configWifiNumberOfBSSID(_ number: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard number >= 1, number <= 15 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configWifiNumberOfBSSID, data: "ed018001" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙定位机制
    static func sb_configBluetoothFixMechanism(_ priority: MKSBSwiftBluetoothFixMechanism,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let type = MKSBSwiftSDKDataAdopter.fetchBluetoothFixMechanismString(priority)
        configData(withTaskID: .configBluetoothFixMechanism, data: "ed018101" + type, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙定位超时时间
    static func sb_configBlePositioningTimeout(_ timeout: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        guard timeout >= 1, timeout <= 10 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configBlePositioningTimeout, data: "ed018201" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙定位成功 MAC 数量
    static func sb_configBlePositioningNumberOfMac(_ number: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        guard number >= 1, number <= 15 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        configData(withTaskID: .configBlePositioningNumberOfMac, data: "ed018301" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 选择
    static func sb_configGPSPositioning(_ type: MKSBSwiftGpsPositioningType,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        configData(withTaskID: .configGPSPositioning, data: "ed018401" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 极限上传模式(L76C)
    static func sb_configLCGpsExtrmeModeStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed01850101" : "ed01850100"
        configData(withTaskID: .configLCGpsExtrmeModeStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 定位超时时间(L76C)
    static func sb_configLCPositioningTimeout(_ timeout: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard timeout >= 60, timeout <= 600 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 2)
        configData(withTaskID: .configLCPositioningTimeout, data: "ed018602" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 PDOP(L76C)
    static func sb_configLCPDOP(_ pdop: Int,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        guard pdop >= 25, pdop <= 100 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(pdop), byteLen: 1)
        configData(withTaskID: .configLCPDOP, data: "ed018701" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 定位数据格式(LR1110)
    static func sb_configLRGPSDataType(_ format: MKSBSwiftDataFormat,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let type = MKSBSwiftSDKDataAdopter.fetchDataFormatString(format)
        configData(withTaskID: .configLRGPSDataType, data: "ed018801" + type, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 定位超时时间(LR1110)
    static func sb_configLRPositioningTimeout(_ timeout: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard timeout >= 5, timeout <= 50 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configLRPositioningTimeout, data: "ed018901" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 搜星数量(LR1110)
    static func sb_configLRStatelliteThreshold(_ threshold: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        guard threshold >= 4, threshold <= 10 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        configData(withTaskID: .configLRStatelliteThreshold, data: "ed018a01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 定位星座(LR1110)
    static func sb_configLRPositioningSystem(_ system: MKSBSwiftPositioningSystem,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let type = MKSBSwiftSDKDataAdopter.fetchLRPositioningSystemString(system)
        configData(withTaskID: .configLRPositioningSystem, data: "ed018b01" + type, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置定位方式选择(LR1110)
    static func sb_configLRAutonomousAiding(_ aiding: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = aiding ? "ed018c0100" : "ed018c0101"
        configData(withTaskID: .configLRAutonomousAiding, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置辅助定位经纬度(LR1110)
    static func sb_configLRLatitude(_ latitude: Int,
                                    longitude: Int,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        guard latitude >= -9000000, latitude <= 9000000,
              longitude >= -18000000, longitude <= 18000000 else {
            paramsError(failedBlock)
            return
        }
        let latitudeString = String(format: "%08x", UInt32(bitPattern: Int32(latitude)))
        let longitudeString = String(format: "%08x", UInt32(bitPattern: Int32(longitude)))
        configData(withTaskID: .configLRLatitudeLongitude, data: "ed018d08" + latitudeString + longitudeString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置星历开始更新事件开关(LR1110)
    static func sb_configLRNotifyOnEphemerisStartStatus(_ start: Bool,
                                                        endStatus end: Bool,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let binary = "000000" + (end ? "1" : "0") + (start ? "1" : "0")
        let commandString = "ed018e01" + MKSwiftBleSDKAdopter.getHexByBinary(binary)
        configData(withTaskID: .configLRNotifyOnEphemerisStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置离线定位功能开关
    static func sb_configOfflineFix(_ isOn: Bool,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed018f0101" : "ed018f0100"
        configData(withTaskID: .configOfflineFix, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 设备 LoRaWAN 信息设置

    /// 配置 LoRaWAN 的 region
    static func sb_configRegion(_ region: MKSBSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed019101" + MKSBSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的入网类型
    static func sb_configModem(_ modem: MKSBSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed01920101" : "ed01920102"
        configData(withTaskID: .configModem, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 devEUI
    static func sb_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        guard !devEUI.isEmpty, devEUI.count == 16, MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configDEVEUI, data: "ed019308" + devEUI, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 appEUI
    static func sb_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        guard !appEUI.isEmpty, appEUI.count == 16, MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configAPPEUI, data: "ed019408" + appEUI, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 appKey
    static func sb_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        guard !appKey.isEmpty, appKey.count == 32, MKSwiftBleSDKAdopter.checkHexCharacter(appKey) else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configAPPKEY, data: "ed019510" + appKey, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 DevAddr
    static func sb_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        guard !devAddr.isEmpty, devAddr.count == 8, MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configDEVADDR, data: "ed019604" + devAddr, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 APPSKEY
    static func sb_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        guard !appSkey.isEmpty, appSkey.count == 32, MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configAPPSKEY, data: "ed019710" + appSkey, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 NwkSKey
    static func sb_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        guard !nwkSkey.isEmpty, nwkSkey.count == 32, MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .configNWKSKEY, data: "ed019810" + nwkSkey, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 CH 值
    static func sb_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        guard chlValue >= 0, chlValue <= 95, chhValue >= chlValue, chhValue <= 95 else {
            paramsError(failedBlock)
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        configData(withTaskID: .configCHValue, data: "ed019902" + lowValue + highValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 DR 值
    static func sb_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        guard drValue >= 0, drValue <= 5 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        configData(withTaskID: .configDRValue, data: "ed019a01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 数据发送策略
    static func sb_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn {
            guard DRL >= 0, DRL <= 6, DRH >= DRL, DRH <= 6, transmissions >= 1, transmissions <= 2 else {
                paramsError(failedBlock)
                return
            }
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed019b04" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 duty cycle
    static func sb_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ed019c0101" : "ed019c0100"
        configData(withTaskID: .configDutyCycleStatus, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 ADR_ACK_LIMIT
    static func sb_configLorawanADRACKLimit(_ value: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard value >= 1, value <= 255 else {
            paramsError(failedBlock)
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        configData(withTaskID: .configLorawanADRACKLimit, data: "ed019d01" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 ADR_ACK_DELAY
    static func sb_configLorawanADRACKDelay(_ value: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard value >= 1, value <= 255 else {
            paramsError(failedBlock)
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        configData(withTaskID: .configLorawanADRACKDelay, data: "ed019e01" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的同步指令间隔
    static func sb_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        guard interval >= 0, interval <= 255 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configTimeSyncInterval, data: "ed019f01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 LoRaWAN 的 LinkCheckReq 间隔
    static func sb_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        guard interval >= 0, interval <= 255 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configNetworkCheckInterval, data: "ed01a001" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置设备信息包上行参数
    static func sb_configDeviceInfoPayloadWithMessageType(_ type: MKSBSwiftLoRaWANMessageType,
                                                         retransmissionTimes times: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        guard times >= 1, times <= 4 else {
            paramsError(failedBlock)
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configDeviceInfoPayload, data: "ed01a102" + typeValue + timeValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置心跳数据包上行参数
    static func sb_configHeartbeatPayloadWithMessageType(_ type: MKSBSwiftLoRaWANMessageType,
                                                        retransmissionTimes times: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        guard times >= 1, times <= 4 else {
            paramsError(failedBlock)
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configHeartbeatPayload, data: "ed01a202" + typeValue + timeValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置低电状态数据包上行参数
    static func sb_configLowPowerPayloadWithMessageType(_ type: MKSBSwiftLoRaWANMessageType,
                                                       retransmissionTimes times: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        guard times >= 1, times <= 4 else {
            paramsError(failedBlock)
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configLowPowerPayload, data: "ed01a302" + typeValue + timeValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置事件信息包上行参数
    static func sb_configEventPayloadWithMessageType(_ type: MKSBSwiftLoRaWANMessageType,
                                                     retransmissionTimes times: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        guard times >= 1, times <= 4 else {
            paramsError(failedBlock)
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configEventPayload, data: "ed01a402" + typeValue + timeValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 GPS 极限定位数据包上行参数
    static func sb_configGPSLimitPayloadWithMessageType(_ type: MKSBSwiftLoRaWANMessageType,
                                                       retransmissionTimes times: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        guard times >= 1, times <= 4 else {
            paramsError(failedBlock)
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configGPSLimitPayload, data: "ed01a502" + typeValue + timeValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置定位数据包上行参数
    static func sb_configPositioningPayloadWithMessageType(_ type: MKSBSwiftLoRaWANMessageType,
                                                          retransmissionTimes times: Int,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        guard times >= 1, times <= 4 else {
            paramsError(failedBlock)
            return
        }
        let typeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        configData(withTaskID: .configPositioningPayload, data: "ed01a602" + typeValue + timeValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 辅助功能

    /// 配置下行请求定位策略
    static func sb_configDownlinkPositioningStrategy(_ strategy: MKSBSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configDownlinkPositioningStrategy, data: "ed01b001" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置闲置功能使能
    static func sb_configManDownDetection(_ detection: Bool,
                                          start: Bool,
                                          end: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let resultValue = "00000" + (end ? "1" : "0") + (start ? "1" : "0") + (detection ? "1" : "0")
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        configData(withTaskID: .configManDownDetectionStatus, data: "ed01b101" + cmdValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 ManDown 定位策略
    static func sb_configManDownPositioningStrategy(_ strategy: MKSBSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configManDownPositioningStrategy, data: "ed01b201" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 ManDown 检测超时时间
    static func sb_configManDownDetectionTimeout(_ timeout: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        guard timeout >= 1, timeout <= 120 else {
            paramsError(failedBlock)
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        configData(withTaskID: .configManDownDetectionTimeout, data: "ed01b301" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 ManDown 定位数据上报间隔
    static func sb_configManDownReportInterval(_ interval: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        guard interval >= 10, interval <= 600 else {
            paramsError(failedBlock)
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configManDownReportInterval, data: "ed01b402" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置报警类型选择
    static func sb_configAlarmType(_ type: MKSBSwiftAlarmType,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        let typeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        configData(withTaskID: .configAlarmType, data: "ed01b501" + typeString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置退出报警按键
    static func sb_configExitAlarmTypeTime(_ time: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard time >= 5, time <= 15 else {
            paramsError(failedBlock)
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        configData(withTaskID: .configExitAlarmTypeTime, data: "ed01b601" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Alert 报警触发按键模式
    static func sb_configAlertAlarmTriggerMode(_ mode: MKSBSwiftAlertAlarmTriggerMode,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mode.rawValue), byteLen: 1)
        configData(withTaskID: .configAlertAlarmTriggerMode, data: "ed01b701" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Alert 报警定位策略
    static func sb_configAlertAlarmPositioningStrategy(_ strategy: MKSBSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configAlertAlarmPositioningStrategy, data: "ed01b801" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Alert 报警事件通知
    static func sb_configAlertAlarmNotifyEventWithStart(_ start: Bool,
                                                        end: Bool,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let resultValue = "000000" + (end ? "1" : "0") + (start ? "1" : "0")
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        configData(withTaskID: .configAlertAlarmNotifyEvent, data: "ed01b901" + cmdValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 SOS 报警触发按键模式
    static func sb_configSosAlarmTriggerMode(_ mode: MKSBSwiftAlertAlarmTriggerMode,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mode.rawValue), byteLen: 1)
        configData(withTaskID: .configSosAlarmTriggerMode, data: "ed01ba01" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 SOS 报警定位策略
    static func sb_configSosAlarmPositioningStrategy(_ strategy: MKSBSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let value = MKSBSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        configData(withTaskID: .configSosAlarmPositioningStrategy, data: "ed01bb01" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 SOS 报警定位数据上报间隔
    static func sb_configSosAlarmReportInterval(_ interval: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        guard interval >= 10, interval <= 600 else {
            paramsError(failedBlock)
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configSosAlarmReportInterval, data: "ed01bc02" + valueString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 SOS 报警事件通知
    static func sb_configSosAlarmNotifyEventWithStart(_ start: Bool,
                                                      end: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let resultValue = "000000" + (end ? "1" : "0") + (start ? "1" : "0")
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        configData(withTaskID: .configSosAlarmNotifyEvent, data: "ed01bd01" + cmdValue, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 存储数据协议

    /// 读取多少天本地存储的数据
    static func sb_readNumberOfDaysStoredData(_ days: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard days >= 1, days <= 65535 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(days), byteLen: 2)
        configData(withTaskID: .readNumberOfDaysStoredData, data: "ed01c002" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 清除存储的所有数据
    static func sb_clearAllDatas(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .clearAllDatas, data: "ed01c100", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 暂停/恢复数据传输
    static func sb_pauseSendLocalData(_ pause: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = pause ? "ed01c20100" : "ed01c20101"
        configData(withTaskID: .pauseSendLocalData, data: commandString, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 室外定位参数

    /// 配置室外蓝牙定位上报间隔
    static func sb_configOutdoorBLEReportInterval(_ interval: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 100 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        configData(withTaskID: .configOutdoorBLEReportInterval, data: "ed01d001" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置室外 GPS 定位上报间隔
    static func sb_configOutdoorGPSReportInterval(_ interval: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 14400 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        configData(withTaskID: .configOutdoorGPSReportInterval, data: "ed01d102" + value, sucBlock: sucBlock, failedBlock: failedBlock)
    }
}
