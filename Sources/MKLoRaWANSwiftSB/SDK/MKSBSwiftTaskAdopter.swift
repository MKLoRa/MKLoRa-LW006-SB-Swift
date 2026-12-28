//
//  MKSBSwiftTaskAdopter.swift
//  MKLoRaWANSwiftSB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 协议数据解析（对应 OC `MKSBTaskAdopter`）
public enum MKSBSwiftTaskAdopter {

    // MARK: - Public method

    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        let readData = characteristic.value ?? Data()
        guard !readData.isEmpty else { return [:] }
        let uuid = characteristic.uuid
        if uuid == CBUUID(string: "2A24") {
            // 产品型号
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["modeID": tempString], operationID: .readDeviceModel)
        }
        if uuid == CBUUID(string: "2A26") {
            // firmware
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["firmware": tempString], operationID: .readFirmware)
        }
        if uuid == CBUUID(string: "2A27") {
            // hardware
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["hardware": tempString], operationID: .readHardware)
        }
        if uuid == CBUUID(string: "2A28") {
            // software
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["software": tempString], operationID: .readSoftware)
        }
        if uuid == CBUUID(string: "2A29") {
            // manufacturer
            let tempString = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["manufacturer": tempString], operationID: .readManufacturer)
        }
        if uuid == CBUUID(string: "AA00") {
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            var state = ""
            if content.count == 10 {
                state = content.bleSubstring(from: 8, length: 2)
            }
            return dataParserGetDataSuccess(["state": state], operationID: .connectPassword)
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
        guard readString.count >= 2 else { return [:] }
        let headerString = readString.bleSubstring(from: 0, length: 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        guard headerString == "ed", readString.count >= 8 else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 6, length: 2))
        guard readData.count == dataLen + 4 else { return [:] }
        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        let content = readString.bleSubstring(from: 8, length: dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.count >= 10 else { return [:] }
        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        if flag == "00" {
            // 读取
            let totalNum = MKSwiftBleSDKAdopter.getDecimalStringWithHex(readString, range: NSRange(location: 6, length: 2))
            let index = MKSwiftBleSDKAdopter.getDecimalStringWithHex(readString, range: NSRange(location: 8, length: 2))
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 10, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            guard readData.count >= 6 + len else { return [:] }
            let subData = readData.subdata(in: 6..<(6 + len))
            let resultDic: [String: Any] = [
                MKSBSwiftTaskKey.totalNum: totalNum,
                MKSBSwiftTaskKey.totalIndex: index,
                MKSBSwiftTaskKey.content: subData,
            ]
            var operationID: MKSBSwiftTaskOperationID = .default
            if cmd == "58" {
                // 读取 Adv Name 过滤规则
                operationID = .readFilterAdvNameList
            }
            return dataParserGetDataSuccess(resultDic, operationID: operationID)
        }
        if flag == "01" {
            // 配置
            var operationID: MKSBSwiftTaskOperationID = .default
            let content = readString.bleSubstring(from: 8, length: 2)
            let success = (content == "01")
            if cmd == "58" {
                // 配置 Adv Name 过滤规则
                operationID = .configFilterAdvNameList
            }
            return dataParserGetDataSuccess(["success": success], operationID: operationID)
        }
        return [:]
    }

    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        var operationID: MKSBSwiftTaskOperationID = .default
        var resultDic: [String: Any] = [:]

        switch cmd {
        case "01":
            break
        case "14":
            // 读取时区
            resultDic = ["timeZone": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .readTimeZone
        case "15":
            // 读取 MAC 地址
            guard content.count >= 12 else { return [:] }
            let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                    content.bleSubstring(from: 0, length: 2),
                                    content.bleSubstring(from: 2, length: 2),
                                    content.bleSubstring(from: 4, length: 2),
                                    content.bleSubstring(from: 6, length: 2),
                                    content.bleSubstring(from: 8, length: 2),
                                    content.bleSubstring(from: 10, length: 2))
            resultDic = ["macAddress": macAddress.uppercased()]
            operationID = .readMacAddress
        case "16":
            // 读取自检故障原因
            resultDic = ["status": content]
            operationID = .readSelftestStatus
        case "17":
            // 读取产测状态
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readPCBAStatus
        case "19":
            // 读取电池电压
            resultDic = ["voltage": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBatteryVoltage
        case "1b":
            // 读取工作模式
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readWorkMode
        case "1c":
            // 读取关机信息上报
            resultDic = ["isOn": (content == "01")]
            operationID = .readShutdownPayloadStatus
        case "1d":
            // 读取按键关机开关状态
            resultDic = ["isOn": (content == "01")]
            operationID = .readOffByButton
        case "1e":
            // 读取低电触发心跳开关状态
            resultDic = ["isOn": (content == "01")]
            operationID = .readLowPowerPayloadStatus
        case "1f":
            // 读取低电百分比
            resultDic = ["prompt": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLowPowerPrompt
        case "20":
            // 读取设备心跳间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readHeartbeatInterval
        case "21":
            // 读取三轴唤醒条件
            resultDic = [
                "threshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readThreeAxisWakeupConditions
        case "22":
            // 读取运动检测判断
            resultDic = [
                "threshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "duration": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readThreeAxisMotionParameters
        case "23":
            // 读取蜂鸣器声效选择
            resultDic = ["buzzer": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBuzzerSoundType
        case "24":
            // 读取马达震动强度
            let value = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 0, length: content.count))
            var intensity = "0"
            if value >= 10 && value < 50 {
                intensity = "1"
            } else if value >= 50 && value < 80 {
                intensity = "2"
            } else if value >= 80 {
                intensity = "3"
            }
            resultDic = ["intensity": intensity]
            operationID = .readVibrationIntensity
        case "25":
            // 读取马达异常状态
            resultDic = ["state": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotorState
        case "27":
            // 读取指示灯功能
            resultDic = ["indicatorSettings": MKSBSwiftSDKDataAdopter.fetchIndicatorSettings(content)]
            operationID = .readIndicatorSettings
        case "28":
            // 读取电池信息
            resultDic = [
                "workTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 8)),
                "advCount": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 8, length: 8)),
                "flashOperationCount": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 16, length: 8)),
                "axisWakeupTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 24, length: 8)),
                "blePostionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 32, length: 8)),
                "wifiPostionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 40, length: 8)),
                "gpsPostionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 48, length: 8)),
                "loraSendCount": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 56, length: 8)),
                "loraPowerConsumption": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 64, length: 8)),
            ]
            operationID = .readBatteryInformation
        case "2b":
            // 充电自动开机开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readAutoPowerOn
        case "2c":
            // 读取硬件版本
            resultDic = ["type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readHardwareType
        case "30":
            // 读取密码开关
            resultDic = ["need": (content == "01")]
            operationID = .readConnectationNeedPassword
        case "31":
            // 读取密码
            let password = contentString(from: data)
            resultDic = ["password": password]
            operationID = .readPassword
        case "32":
            // 读取广播超时时长
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBroadcastTimeout
        case "33":
            // 读取设备 Tx Power
            resultDic = ["txPower": MKSBSwiftSDKDataAdopter.fetchTxPowerValueString(content)]
            operationID = .readTxPower
        case "34":
            // 读取设备广播名称
            resultDic = ["deviceName": contentString(from: data)]
            operationID = .readDeviceName
        case "35":
            // 读取广播间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAdvInterval
        case "3f":
            // 读取待机模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readStandbyModePositioningStrategy
        case "40":
            // 读取定期模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readPeriodicModePositioningStrategy
        case "41":
            // 读取定期模式上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readPeriodicModeReportInterval
        case "42":
            // 读取定时模式定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readTimingModePositioningStrategy
        case "43":
            // 读取定时模式时间点
            resultDic = ["pointList": MKSBSwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)]
            operationID = .readTimingModeReportingTimePoint
        case "44":
            // 读取运动模式事件
            let binaryHex = MKSwiftBleSDKAdopter.binaryByhex(content)
            guard binaryHex.count >= 8 else { return [:] }
            resultDic = [
                "notifyEventOnStart": binaryHex.bleSubstring(from: 7, length: 1) == "1",
                "fixOnStart": binaryHex.bleSubstring(from: 6, length: 1) == "1",
                "notifyEventInTrip": binaryHex.bleSubstring(from: 5, length: 1) == "1",
                "fixInTrip": binaryHex.bleSubstring(from: 4, length: 1) == "1",
                "notifyEventOnEnd": binaryHex.bleSubstring(from: 3, length: 1) == "1",
                "fixOnEnd": binaryHex.bleSubstring(from: 2, length: 1) == "1",
                "fixOnStationaryState": binaryHex.bleSubstring(from: 1, length: 1) == "1",
            ]
            operationID = .readMotionModeEvents
        case "45":
            // 读取运动开始定位上报次数
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeNumberOfFixOnStart
        case "46":
            // 读取运动开始定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModePosStrategyOnStart
        case "47":
            // 读取运动中定位间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeReportIntervalInTrip
        case "48":
            // 读取运动中定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModePosStrategyInTrip
        case "49":
            // 读取运动结束判断时间
            resultDic = ["time": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeTripEndTimeout
        case "4a":
            // 读取运动结束定位次数
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeNumberOfFixOnEnd
        case "4b":
            // 读取运动结束定位间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeReportIntervalOnEnd
        case "4c":
            // 读取运动结束定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModePosStrategyOnEnd
        case "4d":
            // 读取静止状态下的定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModePosStrategyOnStationary
        case "4e":
            // 读取静止状态下的定位间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readMotionModeReportIntervalOnStationary
        case "50":
            // 读取蓝牙扫描 PHY 选择
            resultDic = ["phyType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readScanningPHYType
        case "51":
            // 读取 RSSI 过滤规则
            resultDic = ["rssi": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))"]
            operationID = .readRssiFilterValue
        case "52":
            // 读取广播内容过滤逻辑
            resultDic = ["relationship": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterRelationship
        case "53":
            // 读取精准过滤 MAC 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByMacPreciseMatch
        case "54":
            // 读取反向过滤 MAC 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByMacReverseFilter
        case "55":
            // 读取 MAC 过滤列表
            resultDic = ["macList": MKSBSwiftSDKDataAdopter.parseFilterMacList(content)]
            operationID = .readFilterMACAddressList
        case "56":
            // 读取精准过滤 Adv Name 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByAdvNamePreciseMatch
        case "57":
            // 读取反向过滤 Adv Name 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByAdvNameReverseFilter
        case "59":
            // 读取过滤设备类型开关
            guard content.count >= 24 else { return [:] }
            resultDic = [
                "iBeacon": content.bleSubstring(from: 0, length: 2) == "01",
                "uid": content.bleSubstring(from: 2, length: 2) == "01",
                "url": content.bleSubstring(from: 4, length: 2) == "01",
                "tlm": content.bleSubstring(from: 6, length: 2) == "01",
                "bxp_beacon": content.bleSubstring(from: 8, length: 2) == "01",
                "bxp_deviceInfo": content.bleSubstring(from: 10, length: 2) == "01",
                "bxp_acc": content.bleSubstring(from: 12, length: 2) == "01",
                "bxp_th": content.bleSubstring(from: 14, length: 2) == "01",
                "bxp_button": content.bleSubstring(from: 16, length: 2) == "01",
                "bxp_tag": content.bleSubstring(from: 18, length: 2) == "01",
                "pir": content.bleSubstring(from: 20, length: 2) == "01",
                "other": content.bleSubstring(from: 22, length: 2) == "01",
            ]
            operationID = .readFilterTypeStatus
        case "5a":
            // 读取 iBeacon 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByBeaconStatus
        case "5b":
            // 读取 iBeacon 类型过滤的 Major 范围
            resultDic = [
                "maxValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
                "minValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
            ]
            operationID = .readFilterByBeaconMajorRange
        case "5c":
            // 读取 iBeacon 类型过滤的 Minor 范围
            resultDic = [
                "maxValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
                "minValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
            ]
            operationID = .readFilterByBeaconMinorRange
        case "5d":
            // 读取 iBeacon 类型过滤的 UUID
            resultDic = ["uuid": content]
            operationID = .readFilterByBeaconUUID
        case "5e":
            // 读取 UID 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByUIDStatus
        case "5f":
            // 读取 UID 类型过滤的 Namespace ID
            resultDic = ["namespaceID": content]
            operationID = .readFilterByUIDNamespaceID
        case "60":
            // 读取 UID 类型过滤的 Instance ID
            resultDic = ["instanceID": content]
            operationID = .readFilterByUIDInstanceID
        case "61":
            // 读取 URL 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByURLStatus
        case "62":
            // 读取 URL 类型过滤内容
            var url = ""
            if !content.isEmpty {
                url = contentString(from: data)
            }
            resultDic = ["url": url]
            operationID = .readFilterByURLContent
        case "63":
            // 读取 TLM 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByTLMStatus
        case "64":
            // 读取 TLM 过滤数据类型
            resultDic = ["version": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterByTLMVersion
        case "65":
            // 读取 BXP-iBeacon 类型过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByBXPBeaconStatus
        case "66":
            // 读取 BXP-iBeacon 类型过滤的 Major 范围
            resultDic = [
                "maxValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
                "minValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
            ]
            operationID = .readFilterByBXPBeaconMajorRange
        case "67":
            // 读取 BXP-iBeacon 类型过滤的 Minor 范围
            resultDic = [
                "maxValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
                "minValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
            ]
            operationID = .readFilterByBXPBeaconMinorRange
        case "68":
            // 读取 BXP-iBeacon 类型过滤的 UUID
            resultDic = ["uuid": content]
            operationID = .readFilterByBXPBeaconUUID
        case "6c":
            // 读取 BXP-Button 过滤条件开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readBXPButtonFilterStatus
        case "6d":
            // 读取 BXP-Button 报警过滤开关
            guard content.count >= 8 else { return [:] }
            resultDic = [
                "singlePresse": content.bleSubstring(from: 0, length: 2) == "01",
                "doublePresse": content.bleSubstring(from: 2, length: 2) == "01",
                "longPresse": content.bleSubstring(from: 4, length: 2) == "01",
                "abnormal": content.bleSubstring(from: 6, length: 2) == "01",
            ]
            operationID = .readBXPButtonAlarmFilterStatus
        case "6e":
            // 读取 BXP-TagID 类型开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByBXPTagIDStatus
        case "6f":
            // 读取 BXP-TagID 类型精准过滤 tagID 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readPreciseMatchTagIDStatus
        case "70":
            // 读取 BXP-TagID 类型反向过滤 tagID 开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readReverseFilterTagIDStatus
        case "71":
            // 读取 BXP-TagID 过滤规则
            resultDic = ["tagIDList": MKSBSwiftSDKDataAdopter.parseFilterMacList(content)]
            operationID = .readFilterBXPTagIDList
        case "72":
            // 读取 PIR 过滤开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByPirStatus
        case "73":
            // 读取 PIR 设备过滤 sensor_detection_status
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterByPirDetectionStatus
        case "74":
            // 读取 PIR 设备过滤 sensor_sensitivity
            resultDic = ["sensitivity": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterByPirSensorSensitivity
        case "75":
            // 读取 PIR 设备过滤 door_status
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterByPirDoorStatus
        case "76":
            // 读取 PIR 设备过滤 delay_response_status
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readFilterByPirDelayResponseStatus
        case "77":
            // 读取 PIR 设备 Major 过滤范围
            resultDic = [
                "maxValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
                "minValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
            ]
            operationID = .readFilterByPirMajorRange
        case "78":
            // 读取 PIR 设备 Minor 过滤范围
            resultDic = [
                "maxValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 4)),
                "minValue": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 4)),
            ]
            operationID = .readFilterByPirMinorRange
        case "79":
            // 读取 Other 过滤条件开关
            resultDic = ["isOn": (content == "01")]
            operationID = .readFilterByOtherStatus
        case "7a":
            // 读取 Other 过滤条件的逻辑关系
            resultDic = ["relationship": MKSBSwiftSDKDataAdopter.parseOtherRelationship(content)]
            operationID = .readFilterByOtherRelationship
        case "7b":
            // 读取 Other 的过滤条件列表
            resultDic = ["conditionList": MKSBSwiftSDKDataAdopter.parseOtherFilterConditionList(content)]
            operationID = .readFilterByOtherConditions
        case "7d":
            // 读取 WIFI 定位数据格式
            resultDic = ["dataType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readWifiDataType
        case "7e":
            // 读取 WIFI 定位机制
            resultDic = ["mechanism": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readWifiFixMechanism
        case "7f":
            // 读取 WIFI 定位超时时间
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readWifiPositioningTimeout
        case "80":
            // 读取 WIFI 定位成功 BSSID 数量
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readWifiNumberOfBSSID
        case "81":
            // 读取蓝牙定位机制选择
            resultDic = ["priority": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBluetoothFixMechanism
        case "82":
            // 读取蓝牙定位超时时间
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBlePositioningTimeout
        case "83":
            // 读取蓝牙定位 MAC 数量
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readBlePositioningNumberOfMac
        case "84":
            // 读取 GPS 选择
            resultDic = ["type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readGPSPositioning
        case "85":
            // 读取 GPS 极限上传模式
            resultDic = ["isOn": (content == "01")]
            operationID = .readLCGpsExtrmeModeStatus
        case "86":
            // 读取 GPS 定位超时时间(L76C)
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLCPositioningTimeout
        case "87":
            // 读取 GPS PDOP(L76C)
            resultDic = ["pdop": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLCPDOP
        case "88":
            // 读取 GPS 定位数据格式(LR1110)
            resultDic = ["dataType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLRGPSDataType
        case "89":
            // 读取 GPS 定位超时时间(LR1110)
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLRPositioningTimeout
        case "8a":
            // 读取 GPS 搜星数量(LR1110)
            resultDic = ["number": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLRStatelliteThreshold
        case "8b":
            // 读取定位系统(LR1110)
            resultDic = ["type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLRPositioningSystem
        case "8c":
            // 读取定位方式选择(LR1110)
            resultDic = ["isOn": (content == "00")]
            operationID = .readLRAutonomousAiding
        case "8d":
            // 读取辅助定位经纬度(LR1110)
            guard content.count >= 16 else { return [:] }
            let latitude = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 0, length: 8))
            let longitude = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 8, length: 8))
            resultDic = [
                "latitude": "\(latitude)",
                "longitude": "\(longitude)",
            ]
            operationID = .readLRLatitudeLongitude
        case "8e":
            // 读取星历开始更新事件开关(LR1110)
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            guard binary.count >= 8 else { return [:] }
            resultDic = [
                "start": binary.bleSubstring(from: 7, length: 1) == "1",
                "end": binary.bleSubstring(from: 6, length: 1) == "1",
            ]
            operationID = .readLRNotifyOnEphemerisStatus
        case "8f":
            // 读取离线定位功能开关状态
            resultDic = ["isOn": (content == "01")]
            operationID = .readOfflineFixStatus
        case "90":
            // 读取 LoRaWAN 网络状态
            resultDic = ["status": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanNetworkStatus
        case "91":
            // 读取 LoRaWAN 频段
            resultDic = ["region": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanRegion
        case "92":
            // 读取 LoRaWAN 入网类型
            resultDic = ["modem": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanModem
        case "93":
            // 读取 LoRaWAN DEVEUI
            resultDic = ["devEUI": content]
            operationID = .readLorawanDEVEUI
        case "94":
            // 读取 LoRaWAN APPEUI
            resultDic = ["appEUI": content]
            operationID = .readLorawanAPPEUI
        case "95":
            // 读取 LoRaWAN APPKEY
            resultDic = ["appKey": content]
            operationID = .readLorawanAPPKEY
        case "96":
            // 读取 LoRaWAN DEVADDR
            resultDic = ["devAddr": content]
            operationID = .readLorawanDEVADDR
        case "97":
            // 读取 LoRaWAN APPSKEY
            resultDic = ["appSkey": content]
            operationID = .readLorawanAPPSKEY
        case "98":
            // 读取 LoRaWAN NWKSKEY
            resultDic = ["nwkSkey": content]
            operationID = .readLorawanNWKSKEY
        case "99":
            // 读取 LoRaWAN CH
            resultDic = [
                "CHL": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "CHH": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readLorawanCH
        case "9a":
            // 读取 LoRaWAN DR
            resultDic = ["DR": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanDR
        case "9b":
            // 读取 LoRaWAN 数据发送策略
            guard content.count >= 8 else { return [:] }
            resultDic = [
                "isOn": content.bleSubstring(from: 0, length: 2) == "01",
                "transmissions": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
                "DRL": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 4, length: 2)),
                "DRH": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 6, length: 2)),
            ]
            operationID = .readLorawanUplinkStrategy
        case "9c":
            // 读取 LoRaWAN duty cycle
            resultDic = ["isOn": (content == "01")]
            operationID = .readLorawanDutyCycleStatus
        case "9d":
            // 读取 ADR_ACK_LIMIT
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanADRACKLimit
        case "9e":
            // 读取 ADR_ACK_DELAY
            resultDic = ["value": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanADRACKDelay
        case "9f":
            // 读取 LoRaWAN devtime 指令同步间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanDevTimeSyncInterval
        case "a0":
            // 读取 LoRaWAN LinkCheckReq 指令间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readLorawanNetworkCheckInterval
        case "a1":
            // 读取设备信息包上行配置
            resultDic = [
                "type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "retransmissionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readDeviceInfoPayloadData
        case "a2":
            // 读取心跳数据包上行配置
            resultDic = [
                "type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "retransmissionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readHeartbeatPayloadData
        case "a3":
            // 读取低电状态数据包上行配置
            resultDic = [
                "type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "retransmissionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readLowPowerPayloadData
        case "a4":
            // 读取事件信息包上行配置
            resultDic = [
                "type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "retransmissionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readEventPayloadData
        case "a5":
            // 读取 GPS 极限定位数据包上行配置
            resultDic = [
                "type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "retransmissionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readGPSLimitPayloadData
        case "a6":
            // 读取定位数据包上行配置
            resultDic = [
                "type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: 2)),
                "retransmissionTimes": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 2, length: 2)),
            ]
            operationID = .readPositioningPayloadData
        case "b0":
            // 读取下行请求定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readDownlinkPositioningStrategy
        case "b1":
            // 读取闲置功能使能
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            guard binary.count >= 8 else { return [:] }
            resultDic = [
                "detection": binary.bleSubstring(from: 7, length: 1) == "1",
                "start": binary.bleSubstring(from: 6, length: 1) == "1",
                "end": binary.bleSubstring(from: 5, length: 1) == "1",
            ]
            operationID = .readManDownDetection
        case "b2":
            // 读取 ManDown 定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readManDownPositioningStrategy
        case "b3":
            // 读取 ManDown 检测超时时间
            resultDic = ["timeout": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readManDownDetectionTimeout
        case "b4":
            // 读取 ManDown 定位数据上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readManDownReportInterval
        case "b5":
            // 读取报警类型选择
            resultDic = ["type": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAlarmType
        case "b6":
            // 读取退出报警按键时长
            resultDic = ["time": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readExitAlarmTypeTime
        case "b7":
            // 读取 Alert 报警触发按键模式
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAlertAlarmTriggerMode
        case "b8":
            // 读取 Alert 报警定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readAlertAlarmPositioningStrategy
        case "b9":
            // 读取 Alert 报警事件通知
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            guard binary.count >= 8 else { return [:] }
            resultDic = [
                "start": binary.bleSubstring(from: 7, length: 1) == "1",
                "end": binary.bleSubstring(from: 6, length: 1) == "1",
            ]
            operationID = .readAlertAlarmNotifyStatus
        case "ba":
            // 读取 SOS 报警触发按键模式
            resultDic = ["mode": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readSosAlarmTriggerMode
        case "bb":
            // 读取 SOS 报警定位策略
            resultDic = ["strategy": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readSosAlarmPositioningStrategy
        case "bc":
            // 读取 SOS 报警数据上报时间间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readSosAlarmReportInterval
        case "bd":
            // 读取 SOS 报警事件通知
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            guard binary.count >= 8 else { return [:] }
            resultDic = [
                "start": binary.bleSubstring(from: 7, length: 1) == "1",
                "end": binary.bleSubstring(from: 6, length: 1) == "1",
            ]
            operationID = .readSosAlarmNotifyStatus
        case "d0":
            // 读取室外蓝牙定位上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readOutdoorBLEReportInterval
        case "d1":
            // 读取室外 GPS 定位上报间隔
            resultDic = ["interval": MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 0, length: content.count))]
            operationID = .readOutdoorGPSReportInterval
        default:
            break
        }

        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKSBSwiftTaskOperationID = .default
        let success = (content == "01")

        switch cmd {
        case "01":
            break
        case "10":
            // 关机
            operationID = .powerOff
        case "11":
            // 配置 LoRaWAN 入网
            operationID = .restartDevice
        case "12":
            // 恢复出厂设置
            operationID = .factoryReset
        case "13":
            // 配置时间戳
            operationID = .configDeviceTime
        case "14":
            // 配置时区
            operationID = .configTimeZone
        case "1b":
            // 配置工作模式
            operationID = .configWorkMode
        case "1c":
            // 配置关机信息上报状态
            operationID = .configShutdownPayloadStatus
        case "1d":
            // 配置按键关机开关状态
            operationID = .configOFFByButton
        case "1e":
            // 配置低电触发心跳开关状态
            operationID = .configLowPowerPayloadStatus
        case "1f":
            // 配置低电百分比
            operationID = .configLowPowerPrompt
        case "20":
            // 配置设备心跳间隔
            operationID = .configHeartbeatInterval
        case "21":
            // 配置三轴唤醒条件
            operationID = .configThreeAxisWakeupConditions
        case "22":
            // 配置运动检测判断
            operationID = .configThreeAxisMotionParameters
        case "23":
            // 配置蜂鸣器声效选择
            operationID = .configBuzzerSoundType
        case "24":
            // 配置马达震动强度
            operationID = .configVibrationIntensity
        case "26":
            // 清除马达异常状态
            operationID = .resetMotorState
        case "27":
            // 配置指示灯开关状态
            operationID = .configIndicatorSettings
        case "29":
            // 清除电池电量数据
            operationID = .batteryReset
        case "2b":
            // 配置充电自动开机开关
            operationID = .configAutoPowerOn
        case "30":
            // 配置是否需要连接密码
            operationID = .configNeedPassword
        case "31":
            // 配置连接密码
            operationID = .configPassword
        case "32":
            // 配置蓝牙广播超时时间
            operationID = .configBroadcastTimeout
        case "33":
            // 配置蓝牙 TX Power
            operationID = .configTxPower
        case "34":
            // 配置蓝牙广播名称
            operationID = .configDeviceName
        case "35":
            // 配置蓝牙广播间隔
            operationID = .configAdvInterval
        case "3f":
            // 配置待机模式定位策略
            operationID = .configStandbyModePositioningStrategy
        case "40":
            // 设置定期模式定位策略
            operationID = .configPeriodicModePositioningStrategy
        case "41":
            // 设置定期模式上报间隔
            operationID = .configPeriodicModeReportInterval
        case "42":
            // 设置定时模式定位策略
            operationID = .configTimingModePositioningStrategy
        case "43":
            // 设置定时模式时间点
            operationID = .configTimingModeReportingTimePoint
        case "44":
            // 设置运动模式事件
            operationID = .configMotionModeEvents
        case "45":
            // 设置运动开始定位上报次数
            operationID = .configMotionModeNumberOfFixOnStart
        case "46":
            // 设置运动开始定位策略
            operationID = .configMotionModePosStrategyOnStart
        case "47":
            // 设置运动中定位间隔
            operationID = .configMotionModeReportIntervalInTrip
        case "48":
            // 设置运动中定位策略
            operationID = .configMotionModePosStrategyInTrip
        case "49":
            // 设置运动结束判断时间
            operationID = .configMotionModeTripEndTimeout
        case "4a":
            // 设置运动结束定位次数
            operationID = .configMotionModeNumberOfFixOnEnd
        case "4b":
            // 设置运动结束定位间隔
            operationID = .configMotionModeReportIntervalOnEnd
        case "4c":
            // 设置运动结束定位策略
            operationID = .configMotionModePosStrategyOnEnd
        case "4d":
            // 配置静止状态下的定位策略
            operationID = .configMotionModePosStrategyOnStationary
        case "4e":
            // 配置静止状态下的定位间隔
            operationID = .configMotionModeReportIntervalOnStationary
        case "50":
            // 配置蓝牙扫描 PHY 选择
            operationID = .configScanningPHYType
        case "51":
            // 配置 rssi 过滤规则
            operationID = .configRssiFilterValue
        case "52":
            // 配置广播内容过滤逻辑
            operationID = .configFilterRelationship
        case "53":
            // 配置精准过滤 MAC 开关
            operationID = .configFilterByMacPreciseMatch
        case "54":
            // 配置反向过滤 MAC 开关
            operationID = .configFilterByMacReverseFilter
        case "55":
            // 配置 MAC 过滤规则
            operationID = .configFilterMACAddressList
        case "56":
            // 配置精准过滤 Adv Name 开关
            operationID = .configFilterByAdvNamePreciseMatch
        case "57":
            // 配置反向过滤 Adv Name 开关
            operationID = .configFilterByAdvNameReverseFilter
        case "5a":
            // 配置 iBeacon 类型过滤开关
            operationID = .configFilterByBeaconStatus
        case "5b":
            // 配置 iBeacon 类型过滤 Major 范围
            operationID = .configFilterByBeaconMajor
        case "5c":
            // 配置 iBeacon 类型过滤 Minor 范围
            operationID = .configFilterByBeaconMinor
        case "5d":
            // 配置 iBeacon 类型过滤 UUID
            operationID = .configFilterByBeaconUUID
        case "5e":
            // 配置 UID 类型过滤开关
            operationID = .configFilterByUIDStatus
        case "5f":
            // 配置 UID 类型过滤 Namespace ID
            operationID = .configFilterByUIDNamespaceID
        case "60":
            // 配置 UID 类型过滤 Instance ID
            operationID = .configFilterByUIDInstanceID
        case "61":
            // 配置 URL 类型过滤开关
            operationID = .configFilterByURLStatus
        case "62":
            // 配置 URL 类型过滤的内容
            operationID = .configFilterByURLContent
        case "63":
            // 配置 TLM 类型开关
            operationID = .configFilterByTLMStatus
        case "64":
            // 配置 TLM 过滤数据类型
            operationID = .configFilterByTLMVersion
        case "65":
            // 配置 BXP-iBeacon 类型过滤开关
            operationID = .configFilterByBXPBeaconStatus
        case "66":
            // 配置 BXP-iBeacon 类型过滤 Major 范围
            operationID = .configFilterByBXPBeaconMajor
        case "67":
            // 配置 BXP-iBeacon 类型过滤 Minor 范围
            operationID = .configFilterByBXPBeaconMinor
        case "68":
            // 配置 BXP-iBeacon 类型过滤 UUID
            operationID = .configFilterByBXPBeaconUUID
        case "69":
            // 配置 BXP-DeviceInfo 过滤开关
            operationID = .configFilterByBXPDeviceInfoStatus
        case "6a":
            // 配置 BeaconX Pro-ACC 设备过滤开关
            operationID = .configBXPAccFilterStatus
        case "6b":
            // 配置 BeaconX Pro-TH 设备过滤开关
            operationID = .configBXPTHFilterStatus
        case "6c":
            // 配置 BXP-Button 过滤开关
            operationID = .configFilterByBXPButtonStatus
        case "6d":
            // 配置 BXP-Button 类型过滤内容
            operationID = .configFilterByBXPButtonAlarmStatus
        case "6e":
            // 配置 BXP-TagID 类型过滤开关
            operationID = .configFilterByBXPTagIDStatus
        case "6f":
            // 配置 BXP-TagID 类型精准过滤 Tag-ID 开关
            operationID = .configPreciseMatchTagIDStatus
        case "70":
            // 配置 BXP-TagID 类型反向过滤 Tag-ID 开关
            operationID = .configReverseFilterTagIDStatus
        case "71":
            // 配置 BXP-TagID 过滤规则
            operationID = .configFilterBXPTagIDList
        case "72":
            // 配置 PIR 设备过滤开关
            operationID = .configFilterByPirStatus
        case "73":
            // 配置 PIR 设备过滤 sensor_detection_status
            operationID = .configFilterByPirDetectionStatus
        case "74":
            // 配置 PIR 设备过滤 sensor_sensitivity
            operationID = .configFilterByPirSensorSensitivity
        case "75":
            // 配置 PIR 设备过滤 door_status
            operationID = .configFilterByPirDoorStatus
        case "76":
            // 配置 PIR 设备过滤 delay_response_status
            operationID = .configFilterByPirDelayResponseStatus
        case "77":
            // 配置 PIR 设备 Major 过滤范围
            operationID = .configFilterByPirMajor
        case "78":
            // 配置 PIR 设备 Minor 过滤范围
            operationID = .configFilterByPirMinor
        case "79":
            // 配置 Other 过滤关系开关
            operationID = .configFilterByOtherStatus
        case "7a":
            // 配置 Other 过滤条件逻辑关系
            operationID = .configFilterByOtherRelationship
        case "7b":
            // 配置 Other 过滤条件列表
            operationID = .configFilterByOtherConditions
        case "7d":
            // 配置 WIFI 定位数据格式
            operationID = .configWifiDataType
        case "7e":
            // 配置 wifi 定位机制
            operationID = .configWifiFixMechanism
        case "7f":
            // 配置 WIFI 扫描超时时间
            operationID = .configWifiPositioningTimeout
        case "80":
            // 配置 WIFI 定位成功 BSSID 数量
            operationID = .configWifiNumberOfBSSID
        case "81":
            // 配置蓝牙定位机制
            operationID = .configBluetoothFixMechanism
        case "82":
            // 配置蓝牙定位超时时间
            operationID = .configBlePositioningTimeout
        case "83":
            // 配置蓝牙定位 MAC 数量
            operationID = .configBlePositioningNumberOfMac
        case "84":
            // 配置 GPS 选择
            operationID = .configGPSPositioning
        case "85":
            // 配置 GPS 极限上传模式(L76C)
            operationID = .configLCGpsExtrmeModeStatus
        case "86":
            // 配置 GPS 定位超时时间(L76C)
            operationID = .configLCPositioningTimeout
        case "87":
            // 配置 PDOP(L76C)
            operationID = .configLCPDOP
        case "88":
            // 配置 GPS 定位数据格式(LR1110)
            operationID = .configLRGPSDataType
        case "89":
            // 配置 GPS 定位超时时间(LR1110)
            operationID = .configLRPositioningTimeout
        case "8a":
            // 配置 GPS 搜星数量(LR1110)
            operationID = .configLRStatelliteThreshold
        case "8b":
            // 配置 GPS 定位星座(LR1110)
            operationID = .configLRPositioningSystem
        case "8c":
            // 配置定位方式选择(LR1110)
            operationID = .configLRAutonomousAiding
        case "8d":
            // 配置辅助定位经纬度(LR1110)
            operationID = .configLRLatitudeLongitude
        case "8e":
            // 配置星历开始更新事件开关(LR1110)
            operationID = .configLRNotifyOnEphemerisStatus
        case "8f":
            // 配置离线定位功能开关
            operationID = .configOfflineFix
        case "91":
            // 配置 LoRaWAN 频段
            operationID = .configRegion
        case "92":
            // 配置 LoRaWAN 入网类型
            operationID = .configModem
        case "93":
            // 配置 LoRaWAN DEVEUI
            operationID = .configDEVEUI
        case "94":
            // 配置 LoRaWAN APPEUI
            operationID = .configAPPEUI
        case "95":
            // 配置 LoRaWAN APPKEY
            operationID = .configAPPKEY
        case "96":
            // 配置 LoRaWAN DEVADDR
            operationID = .configDEVADDR
        case "97":
            // 配置 LoRaWAN APPSKEY
            operationID = .configAPPSKEY
        case "98":
            // 配置 LoRaWAN NWKSKEY
            operationID = .configNWKSKEY
        case "99":
            // 配置 LoRaWAN CH
            operationID = .configCHValue
        case "9a":
            // 配置 LoRaWAN DR
            operationID = .configDRValue
        case "9b":
            // 配置 LoRaWAN 数据发送策略
            operationID = .configUplinkStrategy
        case "9c":
            // 配置 LoRaWAN duty cycle
            operationID = .configDutyCycleStatus
        case "9d":
            // 配置 ADR_ACK_LIMIT
            operationID = .configLorawanADRACKLimit
        case "9e":
            // 配置 ADR_ACK_DELAY
            operationID = .configLorawanADRACKDelay
        case "9f":
            // 配置 LoRaWAN devtime 指令同步间隔
            operationID = .configTimeSyncInterval
        case "a0":
            // 配置 LoRaWAN LinkCheckReq 指令间隔
            operationID = .configNetworkCheckInterval
        case "a1":
            // 配置设备信息包上行参数
            operationID = .configDeviceInfoPayload
        case "a2":
            // 配置心跳数据包上行参数
            operationID = .configHeartbeatPayload
        case "a3":
            // 配置低电状态数据包上行参数
            operationID = .configLowPowerPayload
        case "a4":
            // 配置事件信息包上行参数
            operationID = .configEventPayload
        case "a5":
            // 配置 GPS 极限定位数据包上行参数
            operationID = .configGPSLimitPayload
        case "a6":
            // 配置定位数据包上行参数
            operationID = .configPositioningPayload
        case "b0":
            // 配置下行请求定位策略
            operationID = .configDownlinkPositioningStrategy
        case "b1":
            // 配置闲置功能使能
            operationID = .configManDownDetectionStatus
        case "b2":
            // 配置 ManDown 定位策略
            operationID = .configManDownPositioningStrategy
        case "b3":
            // 配置 ManDown 检测超时时间
            operationID = .configManDownDetectionTimeout
        case "b4":
            // 配置 ManDown 定位数据上报间隔
            operationID = .configManDownReportInterval
        case "b5":
            // 配置报警类型选择
            operationID = .configAlarmType
        case "b6":
            // 配置退出报警按键
            operationID = .configExitAlarmTypeTime
        case "b7":
            // 配置 Alert 报警触发按键模式
            operationID = .configAlertAlarmTriggerMode
        case "b8":
            // 配置 Alert 报警定位策略
            operationID = .configAlertAlarmPositioningStrategy
        case "b9":
            // 配置 Alert 报警事件通知
            operationID = .configAlertAlarmNotifyEvent
        case "ba":
            // 配置 SOS 报警触发按键模式
            operationID = .configSosAlarmTriggerMode
        case "bb":
            // 配置 SOS 报警定位策略
            operationID = .configSosAlarmPositioningStrategy
        case "bc":
            // 配置 SOS 报警定位数据上报间隔
            operationID = .configSosAlarmReportInterval
        case "bd":
            // 配置 SOS 报警事件通知
            operationID = .configSosAlarmNotifyEvent
        case "c0":
            // 读取多少天本地存储的数据
            operationID = .readNumberOfDaysStoredData
        case "c1":
            // 清除存储的所有数据
            operationID = .clearAllDatas
        case "c2":
            // 暂停/恢复数据传输
            operationID = .pauseSendLocalData
        case "d0":
            // 配置室外蓝牙定位上报间隔
            operationID = .configOutdoorBLEReportInterval
        case "d1":
            // 配置室外 GPS 定位上报间隔
            operationID = .configOutdoorGPSReportInterval
        default:
            break
        }

        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    // MARK: - Private method

    /// 从原始 data 第 4 个字节开始取 ascii 字符串（对应 OC `[data subdataWithRange:NSMakeRange(4, data.length - 4)]`）
    private static func contentString(from data: Data) -> String {
        guard data.count > 4 else { return "" }
        let subData = data.subdata(in: 4..<data.count)
        return String(data: subData, encoding: .utf8) ?? ""
    }

    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 operationID: MKSBSwiftTaskOperationID) -> [String: Any] {
        ["returnData": returnData, "operationID": operationID.rawValue]
    }
}
