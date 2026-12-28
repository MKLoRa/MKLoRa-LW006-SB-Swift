//
//  MKSBSwiftV2TaskAdopter.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3，CMD占2字节
//  帧格式: HEAD(0xED) + FLAG(00读/01写/02通知) + CMD(2字节) + LEN + DATA
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// V2 协议数据解析（对应 OC `MKSBV2TaskAdopter`）
public enum MKSBSwiftV2TaskAdopter {

    // MARK: - Public method

    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        let readData = characteristic.value ?? Data()
        guard !readData.isEmpty else { return [:] }
        let uuid = characteristic.uuid
        if uuid == CBUUID(string: "2A24") {
            // 产品型号
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["modeID": tempString], operationID: .v2ReadDeviceModel)
        }
        if uuid == CBUUID(string: "2A26") {
            // 固件版本
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["firmware": tempString], operationID: .v2ReadFirmware)
        }
        if uuid == CBUUID(string: "2A27") {
            // 硬件版本
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["hardware": tempString], operationID: .v2ReadHardware)
        }
        if uuid == CBUUID(string: "2A28") {
            // 软件版本
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["software": tempString], operationID: .v2ReadSoftware)
        }
        if uuid == CBUUID(string: "2A29") {
            // 厂商信息
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["manufacturer": tempString], operationID: .v2ReadManufacturer)
        }
        if uuid == CBUUID(string: "AA00") {
            // 密码验证: ed 01 CMD(2字节) 01 01
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            var state = ""
            if content.count >= 12 {
                state = content.bleSubstring(from: 10, length: 2)
            }
            return dataParserGetDataSuccess(["state": state], operationID: .v2ConnectPassword)
        }
        if uuid == CBUUID(string: "AA02") {
            return parseCustomData(readData)
        }
        return [:]
    }

    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.count >= 10, readString.hasPrefix("ed") else {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 8, length: 2))
        guard readData.count == dataLen + 5 else { return [:] }
        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 4).uppercased()
        let content = readString.bleSubstring(from: 10, length: dataLen * 2)
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd)
        }
        if flag == "01" {
            // 配置
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parseCustomReadData(_ content: String, cmd: String) -> [String: Any] {
        var resultDic: [String: Any] = [:]
        var operationID: MKSBSwiftTaskOperationID = .default

        switch cmd {
        case "0011":
            // 产品固件版本
            resultDic = ["firmware": stringWithHex(content)]
            operationID = .v2ReadFirmware
        case "0012":
            // 产品硬件版本
            resultDic = ["hardware": stringWithHex(content)]
            operationID = .v2ReadHardware
        case "0013":
            // 产品需求版本
            resultDic = ["software": stringWithHex(content)]
            operationID = .v2ReadSoftware
        case "0014":
            // 产品型号
            resultDic = ["modeID": stringWithHex(content)]
            operationID = .v2ReadDeviceModel
        case "0015":
            // 芯片 MAC
            guard content.count >= 12 else { return [:] }
            let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                    content.bleSubstring(from: 0, length: 2),
                                    content.bleSubstring(from: 2, length: 2),
                                    content.bleSubstring(from: 4, length: 2),
                                    content.bleSubstring(from: 6, length: 2),
                                    content.bleSubstring(from: 8, length: 2),
                                    content.bleSubstring(from: 10, length: 2))
            resultDic = ["macAddress": macAddress.uppercased()]
            operationID = .v2ReadMacAddress
        case "0016":
            // 马达异常状态
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotorStatus
        case "0018":
            // LR1110 版本信息
            resultDic = [
                "firmware": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
                "hardware": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 2)),
                "type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 6, length: 2)),
            ]
            operationID = .v2ReadLR1110Version
        case "0019":
            // 硬件 GPS 型号
            resultDic = ["gpsModel": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGPSModel
        case "0020":
            // 系统时间
            resultDic = ["timestamp": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadDeviceTime
        case "0021":
            // 时区
            resultDic = ["timeZone": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .v2ReadTimeZone
        case "0022":
            // 设备心跳间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadHeartbeatInterval
        case "0023":
            // 指示灯开关
            resultDic = ["statusList": statusList(with: content)]
            operationID = .v2ReadIndicatorSettings
        case "0025":
            // 按键关机开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadOffByButton
        case "0026":
            // 关机信息包开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadShutdownPayloadStatus
        case "0028":
            // 三轴唤醒条件
            resultDic = [
                "threshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .v2ReadThreeAxisWakeupConditions
        case "0029":
            // 运动检测判断
            resultDic = [
                "threshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .v2ReadThreeAxisMotionParameters
        case "0040":
            // 电池电压,单位 mV
            resultDic = ["voltage": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadBatteryVoltage
        case "0041":
            // 产测状态
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadFactoryTestStatus
        case "0042":
            // 自检状态
            resultDic = ["status": content]
            operationID = .v2ReadSelftestStatus
        case "0104":
            // 低电百分比
            resultDic = ["prompt": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLowPowerPrompt
        case "0106":
            // 低电信息包开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadLowPowerPayloadStatus
        case "0108":
            // 充电自动开机开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadAutoPowerOn
        case "0200":
            // 蓝牙登陆密码开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadConnectationNeedPassword
        case "0201":
            // 蓝牙连接密码
            resultDic = ["password": stringWithHex(content)]
            operationID = .v2ReadPassword
        case "0202":
            // 蓝牙广播超时时间
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadBroadcastTimeout
        case "0203":
            // Beacon 模式开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadBeaconMode
        case "0204":
            // 广播间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadAdvInterval
        case "0205":
            // 蓝牙 TX Power
            resultDic = ["txPower": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .v2ReadTxPower
        case "0206":
            // 广播名称
            resultDic = ["deviceName": stringWithHex(content)]
            operationID = .v2ReadDeviceName
        case "0300":
            // 工作模式
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadWorkMode
        case "0310":
            // 待机模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadStandbyModePosStrategy
        case "0320":
            // 定期模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadPeriodicModePosStrategy
        case "0321":
            // 定期模式上报间隔，单位秒
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadPeriodicModeReportInterval
        case "0330":
            // 定时模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadTimingModePosStrategy
        case "0331":
            // 定时模式时间点，每个时间点2字节，单位为分钟，1440表示24:00:00
            var pointList: [Int] = []
            if content.count >= 4 {
                var index = 0
                while index + 3 < content.count {
                    pointList.append(MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 4)))
                    index += 4
                }
            }
            resultDic = ["pointList": pointList]
            operationID = .v2ReadTimingModeTimePoint
        case "0340":
            // 运动模式-运动开始事件信息开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadMotionModeStartEvent
        case "0341":
            // 运动模式-运动开始定位开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadMotionModeFixOnStart
        case "0342":
            // 运动模式-运动开始定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModePosStrategyOnStart
        case "0343":
            // 运动模式-运动开始定位次数
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModeNumberOfFixOnStart
        case "0350":
            // 运动模式-运动中事件信息开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadMotionModeTripEvent
        case "0351":
            // 运动模式-运动中定位开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadMotionModeFixInTrip
        case "0352":
            // 运动模式-运动中定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModePosStrategyInTrip
        case "0353":
            // 运动模式-运动中定位间隔，单位秒
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModeReportIntervalInTrip
        case "0360":
            // 运动模式-运动结束事件信息开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadMotionModeEndEvent
        case "0361":
            // 运动模式-运动结束定位开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadMotionModeFixOnEnd
        case "0362":
            // 运动模式-运动结束定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModePosStrategyOnEnd
        case "0363":
            // 运动模式-运动结束定位间隔，单位秒
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModeReportIntervalOnEnd
        case "0364":
            // 运动模式-运动结束定位次数
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModeNumberOfFixOnEnd
        case "0365":
            // 运动模式-运动结束判断时间，单位10S
            resultDic = ["time": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModeTripEndTimeout
        case "0370":
            // 运动模式-静止定位开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadMotionModeFixOnStationary
        case "0371":
            // 运动模式-静止状态定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModePosStrategyOnStationary
        case "0372":
            // 运动模式-静止状态上报间隔，单位min
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadMotionModeReportIntervalOnStationary
        case "0600":
            // 下行请求定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadDownlinkPosStrategy
        case "0660":
            // 报警类型选择
            resultDic = ["type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadAlarmType
        case "0670":
            // ManDown 功能开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadManDownStatus
        case "0671":
            // ManDown 检测超时时间
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadManDownTimeout
        case "0672":
            // ManDown 定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadManDownPosStrategy
        case "0673":
            // ManDown 定位上报间隔，单位秒
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadManDownReportInterval
        case "0674":
            // ManDown 开始事件开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadManDownStartEvent
        case "0675":
            // ManDown 结束事件开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadManDownEndEvent
        case "0680":
            // Alert 报警触发按键
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadAlertTriggerMode
        case "0681":
            // Alert 退出报警按键时长
            resultDic = ["exitTime": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadAlertExitTime
        case "0682":
            // Alert 报警定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadAlertPosStrategy
        case "0684":
            // Alert 报警开始事件通知
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadAlertStartEvent
        case "0685":
            // Alert 报警结束事件通知，协议文档标注长度为2字节，按非0即开启处理
            resultDic = ["isOn": MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 0, length: content.count)) != 0]
            operationID = .v2ReadAlertEndEvent
        case "0690":
            // SOS 报警触发按键
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadSosTriggerMode
        case "0691":
            // SOS 按键退出时长
            resultDic = ["exitTime": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadSosExitTime
        case "0692":
            // SOS 报警定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadSosPosStrategy
        case "0693":
            // SOS 持续定位上报间隔，单位秒
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadSosReportInterval
        case "0694":
            // SOS 报警开始事件通知
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadSosStartEvent
        case "0695":
            // SOS 报警结束事件通知，协议文档标注长度为2字节，按非0即开启处理
            resultDic = ["isOn": MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 0, length: content.count)) != 0]
            operationID = .v2ReadSosEndEvent
        case "0800":
            // 离线定位开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadOfflineFixStatus
        case "0801":
            // GPS 极限上传开关
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadLCGpsExtrmeModeStatus
        case "0808":
            // 室外蓝牙定位上报间隔，单位min
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadOutdoorBLEReportInterval
        case "0809":
            // 室外 GPS 定位上报间隔，单位min
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadOutdoorGPSReportInterval
        case "0810":
            // WIFI 定位机制
            resultDic = ["mechanism": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadWifiFixMechanism
        case "0811":
            // WIFI 扫描超时时间，单位s
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadWifiPositioningTimeout
        case "0812":
            // WIFI 定位成功 BSSID 数量
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadWifiNumberOfBSSID
        case "0813":
            // WIFI 定位数据格式
            resultDic = ["dataType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadWifiDataType
        case "0400":
            // PHY 过滤规则
            resultDic = ["phyType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadScanningPHYType
        case "0401":
            // RSSI 过滤规则
            resultDic = ["rssi": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .v2ReadRssiFilterValue
        case "0402":
            // 广播内容过滤逻辑
            resultDic = ["relationship": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadFilterRelationship
        case "0820":
            // 蓝牙定位机制
            resultDic = ["priority": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadBluetoothFixMechanism
        case "0821":
            // 蓝牙定位超时时间，单位s
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadBlePositioningTimeout
        case "0822":
            // 蓝牙定位成功 MAC 数量
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadBlePositioningNumberOfMac
        case "0831":
            // GPS_L76K 定位 PDOP，单位0.1
            resultDic = ["pdop": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLCPDOP
        case "0843":
            // GPS_L76K 粗定位超时时长，单位s
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLCPositioningTimeout
        case "0860":
            // GPS_LR1110 定位数据格式
            resultDic = ["dataType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLRGPSDataType
        case "0861":
            // GPS_LR1110 定位超时时间，单位s
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLRPositioningTimeout
        case "0862":
            // GPS_LR1110 定位搜星数量
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLRStatelliteThreshold
        case "0863":
            // GPS_LR1110 定位星座
            resultDic = ["type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLRPositioningSystem
        case "0864":
            // GPS_LR1110 定位方式选择，0:辅助定位 1:自动扫描定位
            resultDic = ["isOn": (content == "00")]
            operationID = .v2ReadLRAutonomousAiding
        case "0865":
            // GPS_LR1110 辅助定位经纬度
            guard content.count >= 16 else { return [:] }
            let latitude = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 0, length: 8))
            let longitude = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 8, length: 8))
            resultDic = [
                "latitude": "\(latitude)",
                "longitude": "\(longitude)",
            ]
            operationID = .v2ReadLRLatitudeLongitude
        case "0866":
            // 星历更新事件开关
            guard content.count >= 4 else { return [:] }
            resultDic = [
                "start": content.bleSubstring(from: 0, length: 2) == "01",
                "end": content.bleSubstring(from: 2, length: 2) == "01",
            ]
            operationID = .v2ReadLRNotifyOnEphemerisStatus
        case "0380":
            // 定时+定期模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadTimeSegmentedModePosStrategy
        case "0381":
            // 定时+定期模式时间段，每组8字节：起始时间(2)+结束时间(2)+上报间隔(4)
            var periodList: [[String: Any]] = []
            if content.count >= 16 {
                var index = 0
                while index + 15 < content.count {
                    let startHex = content.bleSubstring(from: index, length: 4)
                    let endHex = content.bleSubstring(from: index + 4, length: 4)
                    let intervalHex = content.bleSubstring(from: index + 8, length: 8)
                    periodList.append([
                        "start": MKSwiftBleSDKAdopter.getDecimalStringWithHex(startHex, range: NSRange(location: 0, length: 4)),
                        "end": MKSwiftBleSDKAdopter.getDecimalStringWithHex(endHex, range: NSRange(location: 0, length: 4)),
                        "interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(intervalHex, range: NSRange(location: 0, length: 8)),
                    ])
                    index += 16
                }
            }
            resultDic = ["periodList": periodList]
            operationID = .v2ReadTimeSegmentedModeTimePeriod
        case "0500":
            // LoRaWAN 网络状态
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanNetworkStatus
        case "0501":
            // LoRaWAN 频段
            resultDic = ["region": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanRegion
        case "0502":
            // LoRaWAN 入网类型，1:ABP 2:OTAA
            resultDic = ["modem": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanModem
        case "0503":
            // DEVEUI
            resultDic = ["devEUI": content.uppercased()]
            operationID = .v2ReadLorawanDEVEUI
        case "0504":
            // APPEUI
            resultDic = ["appEUI": content.uppercased()]
            operationID = .v2ReadLorawanAPPEUI
        case "0505":
            // APPKEY
            resultDic = ["appKey": content.uppercased()]
            operationID = .v2ReadLorawanAPPKEY
        case "0506":
            // DEVADDR
            resultDic = ["devAddr": content.uppercased()]
            operationID = .v2ReadLorawanDEVADDR
        case "0507":
            // APPSKEY
            resultDic = ["appSkey": content.uppercased()]
            operationID = .v2ReadLorawanAPPSKEY
        case "0508":
            // NWKSKEY
            resultDic = ["nwkSkey": content.uppercased()]
            operationID = .v2ReadLorawanNWKSKEY
        case "050A":
            // ADR_ACK_LIMIT
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanADRACKLimit
        case "050B":
            // ADR_ACK_DELAY
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanADRACKDelay
        case "050C":
            // DevNonce
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanDevNonce
        case "0520":
            // CH，第一字节为低值，第二字节为高值
            guard content.count >= 4 else { return [:] }
            resultDic = [
                "CHL": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "CHH": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .v2ReadLorawanCH
        case "0521":
            // 入网 DR
            resultDic = ["DR": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanJoinDR
        case "0522":
            // 数据发送策略：ADR开关、发送次数、DR范围
            guard content.count >= 8 else { return [:] }
            resultDic = [
                "isOn": content.bleSubstring(from: 0, length: 2) == "01",
                "transmissions": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
                "DRL": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 2)),
                "DRH": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 6, length: 2)),
            ]
            operationID = .v2ReadLorawanUplinkStrategy
        case "0523":
            // dutycycle
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadLorawanDutyCycle
        case "0540":
            // devtime 间隔，单位小时
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanTimeSyncInterval
        case "0541":
            // linkcheck 间隔，单位小时
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadLorawanNetworkCheckInterval
        case "0701":
            // 网关策略选择
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayStrategy
        case "0702":
            // 网关重复数据过滤规则
            resultDic = ["filter": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayDuplicateFilter
        case "0703":
            // 扫描数据保留策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayRetainStrategy
        case "0704":
            // 扫描数据最大上报长度
            resultDic = ["length": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayMaxReportLength
        case "0705":
            // BXP 设备可单独上报广播包
            resultDic = ["isOn": (content == "01")]
            operationID = .v2ReadGatewayBXPSeparateReport
        case "0710":
            // 定时扫描&立即上报-扫描时长
            resultDic = ["duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayTimingScanDuration
        case "0711":
            // 定时扫描&立即上报-定时扫描时间点
            resultDic = ["pointList": timePointList(with: content)]
            operationID = .v2ReadGatewayTimingScanTimePoint
        case "0718":
            // 定期扫描&立即上报-扫描参数
            guard content.count >= 8 else { return [:] }
            resultDic = [
                "duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
                "interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
            ]
            operationID = .v2ReadGatewayPeriodicScanParams
        case "0720":
            // 扫描常开&定期上报-上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayScanAlwaysReportInterval
        case "0728":
            // 定期扫描&定期上报-扫描参数
            guard content.count >= 12 else { return [:] }
            resultDic = [
                "duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
                "interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
                "reportInterval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 8, length: 4)),
            ]
            operationID = .v2ReadGatewayPeriodicScanReportParams
        case "0730":
            // 扫描常开&定时上报-定时上报时间点
            resultDic = ["pointList": timePointList(with: content)]
            operationID = .v2ReadGatewayScanAlwaysReportTimePoint
        case "0738":
            // 定时扫描&定时上报-扫描时长
            resultDic = ["duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayTimingScanReportDuration
        case "0739":
            // 定时扫描&定时上报-定时扫描时间点
            resultDic = ["pointList": timePointList(with: content)]
            operationID = .v2ReadGatewayTimingScanReportScanPoint
        case "073A":
            // 定时扫描&定时上报-定时上报时间点
            resultDic = ["pointList": timePointList(with: content)]
            operationID = .v2ReadGatewayTimingScanReportReportPoint
        case "0740":
            // 定期扫描&定时上报-扫描参数
            guard content.count >= 8 else { return [:] }
            resultDic = [
                "duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
                "interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
            ]
            operationID = .v2ReadGatewayPeriodicScanReportScanParams
        case "0741":
            // 定期扫描&定时上报-定时上报时间点
            resultDic = ["pointList": timePointList(with: content)]
            operationID = .v2ReadGatewayPeriodicScanReportReportPoint
        case "0B01":
            // 网关 RSSI 过滤规则
            resultDic = ["rssi": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .v2ReadGatewayRssiFilter
        case "0B02":
            // 网关广播内容过滤逻辑
            resultDic = ["relationship": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .v2ReadGatewayFilterRelationship
        case "0B03":
            // 网关设备类型过滤开关，14字节开关
            resultDic = ["statusList": statusList(with: content)]
            operationID = .v2ReadGatewayDeviceTypeFilter
        default:
            // 上行配置，Byte0:确认帧开关，Byte1:确认帧传输次数
            if payloadConfigOperationID(with: cmd) != .default {
                guard content.count >= 4 else { return [:] }
                resultDic = [
                    "type": content.bleSubstring(from: 0, length: 2) == "01",
                    "retransmissionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
                ]
                operationID = payloadConfigOperationID(with: cmd)
            } else if gatewayContentOperationID(with: cmd) != .default {
                // 网关各类型上报内容，按位返回
                resultDic = ["bitList": bitList(with: content)]
                operationID = gatewayContentOperationID(with: cmd)
            }
        }
        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        let success = (content == "01")
        var operationID: MKSBSwiftTaskOperationID = .default

        switch cmd {
        case "0000":
            operationID = .v2PowerOff
        case "0001":
            operationID = .v2RestartDevice
        case "0002":
            operationID = .v2FactoryReset
        case "0017":
            operationID = .v2ClearMotorStatus
        case "0020":
            operationID = .v2ConfigDeviceTime
        case "0021":
            operationID = .v2ConfigTimeZone
        case "0022":
            operationID = .v2ConfigHeartbeatInterval
        case "0023":
            operationID = .v2ConfigIndicatorSettings
        case "0025":
            operationID = .v2ConfigOffByButton
        case "0026":
            operationID = .v2ConfigShutdownPayloadStatus
        case "0028":
            operationID = .v2ConfigThreeAxisWakeupConditions
        case "0029":
            operationID = .v2ConfigThreeAxisMotionParameters
        case "0100":
            operationID = .v2BatteryReset
        case "0104":
            operationID = .v2ConfigLowPowerPrompt
        case "0106":
            operationID = .v2ConfigLowPowerPayloadStatus
        case "0108":
            operationID = .v2ConfigAutoPowerOn
        case "0200":
            operationID = .v2ConfigNeedPassword
        case "0201":
            operationID = .v2ConfigPassword
        case "0202":
            operationID = .v2ConfigBroadcastTimeout
        case "0203":
            operationID = .v2ConfigBeaconMode
        case "0204":
            operationID = .v2ConfigAdvInterval
        case "0205":
            operationID = .v2ConfigTxPower
        case "0206":
            operationID = .v2ConfigDeviceName
        case "0300":
            operationID = .v2ConfigWorkMode
        case "0310":
            operationID = .v2ConfigStandbyModePosStrategy
        case "0320":
            operationID = .v2ConfigPeriodicModePosStrategy
        case "0321":
            operationID = .v2ConfigPeriodicModeReportInterval
        case "0330":
            operationID = .v2ConfigTimingModePosStrategy
        case "0331":
            operationID = .v2ConfigTimingModeTimePoint
        case "0340":
            operationID = .v2ConfigMotionModeStartEvent
        case "0341":
            operationID = .v2ConfigMotionModeFixOnStart
        case "0342":
            operationID = .v2ConfigMotionModePosStrategyOnStart
        case "0343":
            operationID = .v2ConfigMotionModeNumberOfFixOnStart
        case "0350":
            operationID = .v2ConfigMotionModeTripEvent
        case "0351":
            operationID = .v2ConfigMotionModeFixInTrip
        case "0352":
            operationID = .v2ConfigMotionModePosStrategyInTrip
        case "0353":
            operationID = .v2ConfigMotionModeReportIntervalInTrip
        case "0360":
            operationID = .v2ConfigMotionModeEndEvent
        case "0361":
            operationID = .v2ConfigMotionModeFixOnEnd
        case "0362":
            operationID = .v2ConfigMotionModePosStrategyOnEnd
        case "0363":
            operationID = .v2ConfigMotionModeReportIntervalOnEnd
        case "0364":
            operationID = .v2ConfigMotionModeNumberOfFixOnEnd
        case "0365":
            operationID = .v2ConfigMotionModeTripEndTimeout
        case "0370":
            operationID = .v2ConfigMotionModeFixOnStationary
        case "0371":
            operationID = .v2ConfigMotionModePosStrategyOnStationary
        case "0372":
            operationID = .v2ConfigMotionModeReportIntervalOnStationary
        case "0600":
            operationID = .v2ConfigDownlinkPosStrategy
        case "0660":
            operationID = .v2ConfigAlarmType
        case "0670":
            operationID = .v2ConfigManDownStatus
        case "0671":
            operationID = .v2ConfigManDownTimeout
        case "0672":
            operationID = .v2ConfigManDownPosStrategy
        case "0673":
            operationID = .v2ConfigManDownReportInterval
        case "0674":
            operationID = .v2ConfigManDownStartEvent
        case "0675":
            operationID = .v2ConfigManDownEndEvent
        case "0680":
            operationID = .v2ConfigAlertTriggerMode
        case "0681":
            operationID = .v2ConfigAlertExitTime
        case "0682":
            operationID = .v2ConfigAlertPosStrategy
        case "0684":
            operationID = .v2ConfigAlertStartEvent
        case "0685":
            operationID = .v2ConfigAlertEndEvent
        case "0690":
            operationID = .v2ConfigSosTriggerMode
        case "0691":
            operationID = .v2ConfigSosExitTime
        case "0692":
            operationID = .v2ConfigSosPosStrategy
        case "0693":
            operationID = .v2ConfigSosReportInterval
        case "0694":
            operationID = .v2ConfigSosStartEvent
        case "0695":
            operationID = .v2ConfigSosEndEvent
        case "0800":
            operationID = .v2ConfigOfflineFixStatus
        case "0801":
            operationID = .v2ConfigLCGpsExtrmeModeStatus
        case "0808":
            operationID = .v2ConfigOutdoorBLEReportInterval
        case "0809":
            operationID = .v2ConfigOutdoorGPSReportInterval
        case "0810":
            operationID = .v2ConfigWifiFixMechanism
        case "0811":
            operationID = .v2ConfigWifiPositioningTimeout
        case "0812":
            operationID = .v2ConfigWifiNumberOfBSSID
        case "0813":
            operationID = .v2ConfigWifiDataType
        case "0400":
            operationID = .v2ConfigScanningPHYType
        case "0401":
            operationID = .v2ConfigRssiFilterValue
        case "0402":
            operationID = .v2ConfigFilterRelationship
        case "0820":
            operationID = .v2ConfigBluetoothFixMechanism
        case "0821":
            operationID = .v2ConfigBlePositioningTimeout
        case "0822":
            operationID = .v2ConfigBlePositioningNumberOfMac
        case "0831":
            operationID = .v2ConfigLCPDOP
        case "0843":
            operationID = .v2ConfigLCPositioningTimeout
        case "0860":
            operationID = .v2ConfigLRGPSDataType
        case "0861":
            operationID = .v2ConfigLRPositioningTimeout
        case "0862":
            operationID = .v2ConfigLRStatelliteThreshold
        case "0863":
            operationID = .v2ConfigLRPositioningSystem
        case "0864":
            operationID = .v2ConfigLRAutonomousAiding
        case "0865":
            operationID = .v2ConfigLRLatitudeLongitude
        case "0866":
            operationID = .v2ConfigLRNotifyOnEphemerisStatus
        case "0380":
            operationID = .v2ConfigTimeSegmentedModePosStrategy
        case "0381":
            operationID = .v2ConfigTimeSegmentedModeTimePeriod
        case "0501":
            operationID = .v2ConfigLorawanRegion
        case "0502":
            operationID = .v2ConfigLorawanModem
        case "0503":
            operationID = .v2ConfigLorawanDEVEUI
        case "0504":
            operationID = .v2ConfigLorawanAPPEUI
        case "0505":
            operationID = .v2ConfigLorawanAPPKEY
        case "0506":
            operationID = .v2ConfigLorawanDEVADDR
        case "0507":
            operationID = .v2ConfigLorawanAPPSKEY
        case "0508":
            operationID = .v2ConfigLorawanNWKSKEY
        case "050A":
            operationID = .v2ConfigLorawanADRACKLimit
        case "050B":
            operationID = .v2ConfigLorawanADRACKDelay
        case "050C":
            operationID = .v2ConfigLorawanDevNonce
        case "0520":
            operationID = .v2ConfigLorawanCH
        case "0521":
            operationID = .v2ConfigLorawanJoinDR
        case "0522":
            operationID = .v2ConfigLorawanUplinkStrategy
        case "0523":
            operationID = .v2ConfigLorawanDutyCycle
        case "0540":
            operationID = .v2ConfigLorawanTimeSyncInterval
        case "0541":
            operationID = .v2ConfigLorawanNetworkCheckInterval
        case "0701":
            operationID = .v2ConfigGatewayStrategy
        case "0702":
            operationID = .v2ConfigGatewayDuplicateFilter
        case "0703":
            operationID = .v2ConfigGatewayRetainStrategy
        case "0704":
            operationID = .v2ConfigGatewayMaxReportLength
        case "0705":
            operationID = .v2ConfigGatewayBXPSeparateReport
        case "0710":
            operationID = .v2ConfigGatewayTimingScanDuration
        case "0711":
            operationID = .v2ConfigGatewayTimingScanTimePoint
        case "0718":
            operationID = .v2ConfigGatewayPeriodicScanParams
        case "0720":
            operationID = .v2ConfigGatewayScanAlwaysReportInterval
        case "0728":
            operationID = .v2ConfigGatewayPeriodicScanReportParams
        case "0730":
            operationID = .v2ConfigGatewayScanAlwaysReportTimePoint
        case "0738":
            operationID = .v2ConfigGatewayTimingScanReportDuration
        case "0739":
            operationID = .v2ConfigGatewayTimingScanReportScanPoint
        case "073A":
            operationID = .v2ConfigGatewayTimingScanReportReportPoint
        case "0740":
            operationID = .v2ConfigGatewayPeriodicScanReportScanParams
        case "0741":
            operationID = .v2ConfigGatewayPeriodicScanReportReportPoint
        case "0B01":
            operationID = .v2ConfigGatewayRssiFilter
        case "0B02":
            operationID = .v2ConfigGatewayFilterRelationship
        case "0B03":
            operationID = .v2ConfigGatewayDeviceTypeFilter
        default:
            if configPayloadOperationID(with: cmd) != .default {
                operationID = configPayloadOperationID(with: cmd)
            } else if configGatewayContentOperationID(with: cmd) != .default {
                operationID = configGatewayContentOperationID(with: cmd)
            }
        }
        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    // MARK: - private method

    private static func payloadConfigOperationID(with cmd: String) -> MKSBSwiftTaskOperationID {
        let operationIDs: [String: MKSBSwiftTaskOperationID] = [
            "0550": .v2ReadDeviceInfoPayloadConfig,
            "0551": .v2ReadHeartbeatPayloadConfig,
            "0552": .v2ReadLowPowerPayloadConfig,
            "0553": .v2ReadShutdownPayloadConfig,
            "0554": .v2ReadEventPayloadConfig,
            "0555": .v2ReadPositioningPayloadConfig,
            "0556": .v2ReadBatteryPayloadConfig,
            "055A": .v2ReadLocalStoragePayloadConfig,
            "055B": .v2ReadGPSLimitPayloadConfig,
            "055C": .v2ReadGatewayPayloadConfig,
            "055D": .v2ReadProductConfigPayloadConfig,
        ]
        return operationIDs[cmd] ?? .default
    }

    private static func configPayloadOperationID(with cmd: String) -> MKSBSwiftTaskOperationID {
        let operationIDs: [String: MKSBSwiftTaskOperationID] = [
            "0550": .v2ConfigDeviceInfoPayloadConfig,
            "0551": .v2ConfigHeartbeatPayloadConfig,
            "0552": .v2ConfigLowPowerPayloadConfig,
            "0553": .v2ConfigShutdownPayloadConfig,
            "0554": .v2ConfigEventPayloadConfig,
            "0555": .v2ConfigPositioningPayloadConfig,
            "0556": .v2ConfigBatteryPayloadConfig,
            "055A": .v2ConfigLocalStoragePayloadConfig,
            "055B": .v2ConfigGPSLimitPayloadConfig,
            "055C": .v2ConfigGatewayPayloadConfig,
            "055D": .v2ConfigProductConfigPayloadConfig,
        ]
        return operationIDs[cmd] ?? .default
    }

    private static func gatewayContentOperationID(with cmd: String) -> MKSBSwiftTaskOperationID {
        let operationIDs: [String: MKSBSwiftTaskOperationID] = [
            "0750": .v2ReadGatewayBeaconContent,
            "0751": .v2ReadGatewayUIDContent,
            "0752": .v2ReadGatewayURLContent,
            "0753": .v2ReadGatewayTLMContent,
            "0754": .v2ReadGatewayBXPAccContent,
            "0755": .v2ReadGatewayBXPTHContent,
            "0756": .v2ReadGatewayBXPInfoContent,
            "0757": .v2ReadGatewayBXPTagContent,
            "0759": .v2ReadGatewayBXPTofContent,
            "075A": .v2ReadGatewayBXPPirContent,
            "075B": .v2ReadGatewayBXPBeaconContent,
            "075C": .v2ReadGatewayBXPButtonContent,
            "075D": .v2ReadGatewayNanoBeaconContent,
        ]
        return operationIDs[cmd] ?? .default
    }

    private static func configGatewayContentOperationID(with cmd: String) -> MKSBSwiftTaskOperationID {
        let operationIDs: [String: MKSBSwiftTaskOperationID] = [
            "0750": .v2ConfigGatewayBeaconContent,
            "0751": .v2ConfigGatewayUIDContent,
            "0752": .v2ConfigGatewayURLContent,
            "0753": .v2ConfigGatewayTLMContent,
            "0754": .v2ConfigGatewayBXPAccContent,
            "0755": .v2ConfigGatewayBXPTHContent,
            "0756": .v2ConfigGatewayBXPInfoContent,
            "0757": .v2ConfigGatewayBXPTagContent,
            "0759": .v2ConfigGatewayBXPTofContent,
            "075A": .v2ConfigGatewayBXPPirContent,
            "075B": .v2ConfigGatewayBXPBeaconContent,
            "075C": .v2ConfigGatewayBXPButtonContent,
            "075D": .v2ConfigGatewayNanoBeaconContent,
        ]
        return operationIDs[cmd] ?? .default
    }

    /// 开关状态数组，每字节 01 表示开启
    private static func statusList(with content: String) -> [Bool] {
        var statusList: [Bool] = []
        guard content.count >= 2 else { return statusList }
        var index = 0
        while index + 1 < content.count {
            statusList.append(content.bleSubstring(from: index, length: 2) == "01")
            index += 2
        }
        return statusList
    }

    /// 时间点数组，每字节表示10分钟单位（1~144）
    private static func timePointList(with content: String) -> [Int] {
        var pointList: [Int] = []
        guard content.count >= 2 else { return pointList }
        var index = 0
        while index + 1 < content.count {
            let value = content.bleSubstring(from: index, length: 2)
            pointList.append(MKSwiftBleSDKAdopter.getDecimalWithHex(value, range: NSRange(location: 0, length: 2)))
            index += 2
        }
        return pointList
    }

    /// 按位解析，Bit0 对应第一个字节最低位
    private static func bitList(with content: String) -> [Bool] {
        var bitList: [Bool] = []
        guard content.count >= 2 else { return bitList }
        var index = 0
        while index + 1 < content.count {
            let value = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 2))
            for bit in 0..<8 {
                bitList.append(((value >> bit) & 0x01) == 1)
            }
            index += 2
        }
        return bitList
    }

    /// 十六进制内容转 ascii 字符串
    private static func stringWithHex(_ content: String) -> String {
        guard !content.isEmpty else { return "" }
        return String(data: MKSwiftBleSDKAdopter.stringToData(content), encoding: .utf8) ?? ""
    }

    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 operationID: MKSBSwiftTaskOperationID) -> [String: Any] {
        guard !returnData.isEmpty else { return [:] }
        return ["operationID": operationID.rawValue, "returnData": returnData]
    }
}
