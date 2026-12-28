//
//  MKSBSwiftV2Interface.swift
//  MKLoRaWANSwiftSB
//
//  V2 协议接口（对应 OC `MKSBV2Interface`，CMD 占 2 字节）
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

public enum MKSBSwiftV2Interface {

    // MARK: - Private method

    private static func readData(withTaskID taskID: MKSBSwiftTaskOperationID,
                                 cmd: String,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        sb_v2_readDataWithCmd(cmd, taskID: taskID, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    private static func configData(withTaskID taskID: MKSBSwiftTaskOperationID,
                                   cmd: String,
                                   data: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        sb_v2_configDataWithCmd(cmd, data: data, taskID: taskID, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    private static func paramsError(_ failedBlock: @escaping (Error) -> Void) {
        failedBlock(MKSBSwiftError.operation("Params error"))
    }

    /// ascii 字符串转十六进制指令内容，每字节占 2 位
    private static func asciiHexString(_ string: String) -> String {
        var value = ""
        for char in string.utf16 {
            var tempString = String(format: "%1lx", UInt(char))
            if tempString.count == 1 {
                tempString = "0" + tempString
            }
            value += tempString
        }
        return value
    }

    // MARK: - 设备信息

    /// 读取产品固件版本
    public static func sb_v2_readFirmware(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addV2ReadTaskWithTaskID(.v2ReadFirmware,
                                                               characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_firmware,
                                                               successBlock: sucBlock,
                                                               failureBlock: failedBlock)
    }

    /// 读取产品硬件版本
    public static func sb_v2_readHardware(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addV2ReadTaskWithTaskID(.v2ReadHardware,
                                                               characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_hardware,
                                                               successBlock: sucBlock,
                                                               failureBlock: failedBlock)
    }

    /// 读取产品需求版本
    public static func sb_v2_readSoftware(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addV2ReadTaskWithTaskID(.v2ReadSoftware,
                                                               characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_software,
                                                               successBlock: sucBlock,
                                                               failureBlock: failedBlock)
    }

    /// 读取产品型号
    public static func sb_v2_readDeviceModel(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addV2ReadTaskWithTaskID(.v2ReadDeviceModel,
                                                               characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_deviceModel,
                                                               successBlock: sucBlock,
                                                               failureBlock: failedBlock)
    }

    /// 读取厂商信息
    public static func sb_v2_readManufacturer(sucBlock: @escaping ([String: Any]) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        MKSBSwiftCentralManager.shared.addV2ReadTaskWithTaskID(.v2ReadManufacturer,
                                                               characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_manufacturer,
                                                               successBlock: sucBlock,
                                                               failureBlock: failedBlock)
    }

    /// 读取芯片 MAC
    public static func sb_v2_readMacAddress(sucBlock: @escaping ([String: Any]) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadMacAddress, cmd: "0015", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取 LR1110 版本信息
    public static func sb_v2_readLR1110Version(sucBlock: @escaping ([String: Any]) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadLR1110Version, cmd: "0018", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取硬件 GPS 型号
    public static func sb_v2_readGPSModel(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadGPSModel, cmd: "0019", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取马达异常状态
    public static func sb_v2_readMotorStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadMotorStatus, cmd: "0016", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 清除马达异常状态
    public static func sb_v2_clearMotorStatus(sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2ClearMotorStatus, cmd: "0017", data: "", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取电池电压
    public static func sb_v2_readBatteryVoltage(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadBatteryVoltage, cmd: "0040", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取产测状态
    public static func sb_v2_readFactoryTestStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadFactoryTestStatus, cmd: "0041", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取自检状态
    public static func sb_v2_readSelftestStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadSelftestStatus, cmd: "0042", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 系统参数

    /// 读取系统时间
    public static func sb_v2_readDeviceTime(sucBlock: @escaping ([String: Any]) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadDeviceTime, cmd: "0020", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置系统时间
    public static func sb_v2_configDeviceTime(_ timestamp: Int64,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timestamp), byteLen: 4)
        configData(withTaskID: .v2ConfigDeviceTime, cmd: "0020", data: value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取时区
    public static func sb_v2_readTimeZone(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadTimeZone, cmd: "0021", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置时区
    public static func sb_v2_configTimeZone(_ timeZone: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard timeZone >= -24, timeZone <= 28 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigTimeZone,
                   cmd: "0021",
                   data: MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 读取设备心跳间隔
    public static func sb_v2_readHeartbeatInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadHeartbeatInterval, cmd: "0022", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置设备心跳间隔
    public static func sb_v2_configHeartbeatInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        guard interval >= 300, interval <= 86400 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigHeartbeatInterval,
                   cmd: "0022",
                   data: MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 读取指示灯开关
    public static func sb_v2_readIndicatorSettings(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadIndicatorSettings, cmd: "0023", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置指示灯开关
    public static func sb_v2_configIndicatorSettings(_ statusList: [Bool],
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        guard statusList.count == 11 else {
            paramsError(failedBlock)
            return
        }
        var value = ""
        for status in statusList {
            value += (status ? "01" : "00")
        }
        configData(withTaskID: .v2ConfigIndicatorSettings, cmd: "0023", data: value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取按键关机开关
    public static func sb_v2_readOffByButtonStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadOffByButton, cmd: "0025", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置按键关机开关
    public static func sb_v2_configOffByButtonStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2ConfigOffByButton, cmd: "0025", data: isOn ? "01" : "00", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取关机信息包开关
    public static func sb_v2_readShutdownPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadShutdownPayloadStatus, cmd: "0026", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置关机信息包开关
    public static func sb_v2_configShutdownPayloadStatus(_ isOn: Bool,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2ConfigShutdownPayloadStatus, cmd: "0026", data: isOn ? "01" : "00", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取三轴唤醒条件
    public static func sb_v2_readThreeAxisWakeupConditions(sucBlock: @escaping ([String: Any]) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadThreeAxisWakeupConditions, cmd: "0028", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置三轴唤醒条件
    public static func sb_v2_configThreeAxisWakeupConditions(_ threshold: Int,
                                                             duration: Int,
                                                             sucBlock: @escaping () -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        guard threshold >= 1, threshold <= 20, duration >= 1, duration <= 10 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .v2ConfigThreeAxisWakeupConditions, cmd: "0028", data: value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取运动检测判断
    public static func sb_v2_readThreeAxisMotionParameters(sucBlock: @escaping ([String: Any]) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadThreeAxisMotionParameters, cmd: "0029", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置运动检测判断
    public static func sb_v2_configThreeAxisMotionParameters(_ threshold: Int,
                                                             duration: Int,
                                                             sucBlock: @escaping () -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        guard threshold >= 10, threshold <= 250, duration >= 1, duration <= 50 else {
            paramsError(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        configData(withTaskID: .v2ConfigThreeAxisMotionParameters, cmd: "0029", data: value, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 设备控制

    /// 设备关机
    public static func sb_v2_powerOff(sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2PowerOff, cmd: "0000", data: "", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 重启设备
    public static func sb_v2_restartDevice(sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2RestartDevice, cmd: "0001", data: "", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 恢复默认参数
    public static func sb_v2_factoryReset(sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2FactoryReset, cmd: "0002", data: "", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 电池管理

    /// 清除电池电量数据
    public static func sb_v2_clearBatteryData(sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2BatteryReset, cmd: "0100", data: "", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取低电百分比
    public static func sb_v2_readLowPowerPrompt(sucBlock: @escaping ([String: Any]) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadLowPowerPrompt, cmd: "0104", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置低电百分比
    public static func sb_v2_configLowPowerPrompt(_ prompt: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        guard prompt >= 0, prompt <= 5 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigLowPowerPrompt,
                   cmd: "0104",
                   data: MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt), byteLen: 1),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 读取低电信息包开关
    public static func sb_v2_readLowPowerPayloadStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadLowPowerPayloadStatus, cmd: "0106", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置低电信息包开关
    public static func sb_v2_configLowPowerPayloadStatus(_ isOn: Bool,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2ConfigLowPowerPayloadStatus, cmd: "0106", data: isOn ? "01" : "00", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取充电自动开机开关
    public static func sb_v2_readAutoPowerOnStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadAutoPowerOn, cmd: "0108", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置充电自动开机开关
    public static func sb_v2_configAutoPowerOnStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2ConfigAutoPowerOn, cmd: "0108", data: isOn ? "01" : "00", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 蓝牙广播参数

    /// 读取蓝牙登陆密码开关
    public static func sb_v2_readNeedPasswordStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadConnectationNeedPassword, cmd: "0200", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙登陆密码开关
    public static func sb_v2_configNeedPasswordStatus(_ need: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2ConfigNeedPassword, cmd: "0200", data: need ? "01" : "00", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蓝牙连接密码
    public static func sb_v2_readPassword(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadPassword, cmd: "0201", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙连接密码
    public static func sb_v2_configPassword(_ password: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard !password.isEmpty, password.count == 8 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigPassword, cmd: "0201", data: asciiHexString(password), sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取蓝牙广播超时时间
    public static func sb_v2_readBroadcastTimeout(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadBroadcastTimeout, cmd: "0202", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙广播超时时间
    public static func sb_v2_configBroadcastTimeout(_ timeout: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        guard timeout >= 1, timeout <= 60 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigBroadcastTimeout,
                   cmd: "0202",
                   data: MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 读取 Beacon 模式开关
    public static func sb_v2_readBeaconModeStatus(sucBlock: @escaping ([String: Any]) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadBeaconMode, cmd: "0203", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置 Beacon 模式开关
    public static func sb_v2_configBeaconModeStatus(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .v2ConfigBeaconMode, cmd: "0203", data: isOn ? "01" : "00", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 读取广播间隔
    public static func sb_v2_readAdvInterval(sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadAdvInterval, cmd: "0204", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置广播间隔
    public static func sb_v2_configAdvInterval(_ interval: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        guard interval >= 1, interval <= 100 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigAdvInterval,
                   cmd: "0204",
                   data: MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 读取蓝牙 TX Power
    public static func sb_v2_readTxPower(sucBlock: @escaping ([String: Any]) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadTxPower, cmd: "0205", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置蓝牙 TX Power
    public static func sb_v2_configTxPower(_ txPower: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let supportList = [-40, -20, -16, -12, -8, -4, 0, 2, 3, 4, 5, 6, 7, 8]
        guard supportList.contains(txPower) else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigTxPower,
                   cmd: "0205",
                   data: MKSwiftBleSDKAdopter.hexStringFromSignedNumber(txPower),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// 读取广播名称
    public static func sb_v2_readDeviceName(sucBlock: @escaping ([String: Any]) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadDeviceName, cmd: "0206", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置广播名称
    public static func sb_v2_configDeviceName(_ deviceName: String,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard deviceName.count <= 20 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigDeviceName, cmd: "0206", data: asciiHexString(deviceName), sucBlock: sucBlock, failedBlock: failedBlock)
    }

    // MARK: - 工作模式

    /// 读取工作模式
    public static func sb_v2_readWorkMode(sucBlock: @escaping ([String: Any]) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .v2ReadWorkMode, cmd: "0300", sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 配置工作模式
    public static func sb_v2_configWorkMode(_ workMode: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard workMode >= 0, workMode <= 4 else {
            paramsError(failedBlock)
            return
        }
        configData(withTaskID: .v2ConfigWorkMode,
                   cmd: "0300",
                   data: MKSwiftBleSDKAdopter.fetchHexValue(UInt(workMode), byteLen: 1),
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 通用指令

    /// 通用读取指令，`cmd` 为 2 字节的命令字
    public static func sb_v2_readDataWithCmd(_ cmd: String,
                                             taskID: MKSBSwiftTaskOperationID,
                                             sucBlock: @escaping ([String: Any]) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        // ed 00 CMD(2字节) 00
        let commandString = "ed00" + cmd + "00"
        MKSBSwiftCentralManager.shared.addV2TaskWithTaskID(taskID,
                                                           characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_custom,
                                                           commandData: commandString,
                                                           successBlock: sucBlock,
                                                           failureBlock: failedBlock)
    }

    /// 通用配置指令，`cmd` 为 2 字节的命令字，`data` 为十六进制内容
    public static func sb_v2_configDataWithCmd(_ cmd: String,
                                               data: String,
                                               taskID: MKSBSwiftTaskOperationID,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        // ed 01 CMD(2字节) LEN DATA
        let dataString = data
        let lenString = String(format: "%02lx", UInt(dataString.count / 2))
        let commandString = "ed01" + cmd + lenString + dataString
        MKSBSwiftCentralManager.shared.addV2TaskWithTaskID(taskID,
                                                           characteristic: MKSBSwiftCentralManager.shared.peripheral()?.sb_custom,
                                                           commandData: commandString,
                                                           successBlock: { _ in
            sucBlock()
        }, failureBlock: failedBlock)
    }
}
