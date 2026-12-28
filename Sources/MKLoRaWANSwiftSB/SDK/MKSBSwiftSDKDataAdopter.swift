//
//  MKSBSwiftSDKDataAdopter.swift
//  MKLoRaWANSwiftSB
//

import Foundation

import MKSwiftBleModule

/// 协议数据转换（对应 OC `MKSBSDKDataAdopter`）
public enum MKSBSwiftSDKDataAdopter {

    public static func lorawanRegionString(_ region: MKSBSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923: return "00"
        case .au915: return "01"
        case .cn470: return "02"
        case .cn779: return "03"
        case .eu433: return "04"
        case .eu868: return "05"
        case .kr920: return "06"
        case .in865: return "07"
        case .us915: return "08"
        case .ru864: return "09"
        case .as923_1: return "0a"
        case .as923_2: return "0b"
        case .as923_3: return "0c"
        case .as923_4: return "0d"
        }
    }

    public static func fetchTxPower(_ txPower: MKSBSwiftTxPower) -> String {
        switch txPower {
        case .eight8dBm: return "08"
        case .seven7dBm: return "07"
        case .six6dBm: return "06"
        case .five5dBm: return "05"
        case .four4dBm: return "04"
        case .three3dBm: return "03"
        case .two2dBm: return "02"
        case .zero0dBm: return "00"
        case .neg4dBm: return "fc"
        case .neg8dBm: return "f8"
        case .neg12dBm: return "f4"
        case .neg16dBm: return "f0"
        case .neg20dBm: return "ec"
        case .neg40dBm: return "d8"
        }
    }

    /// 实际值转换为 0dBm、4dBm 等
    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "08": return "8dBm"
        case "07": return "7dBm"
        case "06": return "6dBm"
        case "05": return "5dBm"
        case "04": return "4dBm"
        case "03": return "3dBm"
        case "02": return "2dBm"
        case "00": return "0dBm"
        case "fc": return "-4dBm"
        case "f8": return "-8dBm"
        case "f4": return "-12dBm"
        case "f0": return "-16dBm"
        case "ec": return "-20dBm"
        case "d8": return "-40dBm"
        default: return "0dBm"
        }
    }

    public static func fetchDataFormatString(_ dataType: MKSBSwiftDataFormat) -> String {
        switch dataType {
        case .das: return "00"
        case .customer: return "01"
        }
    }

    public static func fetchPHYTypeString(_ mode: MKSBSwiftPHYMode) -> String {
        switch mode {
        case .ble4: return "00"
        case .ble5: return "01"
        case .ble4AndBle5: return "02"
        case .codedBle5: return "03"
        }
    }

    /// 过滤的 mac 列表
    public static func parseFilterMacList(_ content: String) -> [String] {
        guard !content.isEmpty, content.count >= 4 else { return [] }
        var index = 0
        var dataList: [String] = []
        for _ in 0..<content.count {
            if index >= content.count { break }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) { break }
            let subContent = content.bleSubstring(from: index, length: subLen * 2)
            index += subLen * 2
            dataList.append(subContent)
        }
        return dataList
    }

    /// 过滤的 Adv Name 列表（分帧数据拼接后解析）
    public static func parseFilterAdvNameList(_ contentList: [Data]) -> [String] {
        guard !contentList.isEmpty else { return [] }
        var contentData = Data()
        for data in contentList {
            contentData.append(data)
        }
        guard !contentData.isEmpty else { return [] }
        var index = 0
        var advNameList: [String] = []
        for _ in 0..<contentData.count {
            if index >= contentData.count { break }
            let lenString = MKSwiftBleSDKAdopter.hexStringFromData(contentData.subdata(in: index..<(index + 1)))
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(lenString, range: NSRange(location: 0, length: lenString.count))
            guard index + 1 + subLen <= contentData.count else { break }
            let subData = contentData.subdata(in: (index + 1)..<(index + 1 + subLen))
            if let advName = String(data: subData, encoding: .utf8) {
                advNameList.append(advName)
            }
            index += (subLen + 1)
        }
        return advNameList
    }

    /// 过滤的 url（分帧数据拼接后解析）
    public static func parseFilterUrlContent(_ contentList: [Data]) -> String {
        guard !contentList.isEmpty else { return "" }
        var contentData = Data()
        for data in contentList {
            contentData.append(data)
        }
        guard !contentData.isEmpty else { return "" }
        return String(data: contentData, encoding: .utf8) ?? ""
    }

    /// 将协议中的数值对应到原型中去
    public static func parseOtherRelationship(_ other: String) -> String {
        guard !other.isEmpty else { return "0" }
        switch other {
        case "00": return "0"     // A
        case "01": return "1"     // A&B
        case "02": return "2"     // A|B
        case "03": return "3"     // A & B & C
        case "04": return "4"     // (A & B) | C
        case "05": return "5"     // A | B | C
        default: return "0"
        }
    }

    /// 解析 Other 当前过滤条件列表
    public static func parseOtherFilterConditionList(_ content: String) -> [[String: Any]] {
        guard !content.isEmpty, content.count >= 4 else { return [] }
        var index = 0
        var dataList: [[String: Any]] = []
        for _ in 0..<content.count {
            if index >= content.count { break }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) { break }
            let subContent = content.bleSubstring(from: index, length: subLen * 2)
            guard subContent.count >= 6 else { break }
            let type = subContent.bleSubstring(from: 0, length: 2)
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent, range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent, range: NSRange(location: 4, length: 2))
            let data = subContent.bleSubstring(from: 6, length: subContent.count - 6)
            index += subLen * 2
            dataList.append([
                "type": type,
                "start": start,
                "end": end,
                "data": data,
            ])
        }
        return dataList
    }

    public static func parseOtherRelationshipToCmd(_ relationship: MKSBSwiftFilterByOther) -> String {
        switch relationship {
        case .a: return "00"
        case .ab: return "01"
        case .aOrB: return "02"
        case .abc: return "03"
        case .abOrC: return "04"
        case .aOrBOrC: return "05"
        }
    }

    public static func isConfirmRawFilterProtocol(_ params: MKSBSwiftBLEFilterRawDataProtocol) -> Bool {
        if params.dataType.isEmpty {
            // 新需求，DataType 为空等同于 00
            params.dataType = "00"
        }
        if params.dataType == "00" {
            params.minIndex = 0
            params.maxIndex = 0
        }
        guard params.dataType.count == 2,
              MKSwiftBleSDKAdopter.checkHexCharacter(params.dataType) else {
            return false
        }
        if params.minIndex == 0 && params.maxIndex == 0 {
            guard !params.rawData.isEmpty,
                  params.rawData.count <= 58,
                  MKSwiftBleSDKAdopter.checkHexCharacter(params.rawData),
                  params.rawData.count % 2 == 0 else {
                return false
            }
            return true
        }
        if params.minIndex < 0 || params.minIndex > 29 || params.maxIndex < 0 || params.maxIndex > 29 {
            return false
        }
        if params.minIndex == 0 && params.maxIndex != 0 {
            return false
        }
        if params.maxIndex < params.minIndex {
            return false
        }
        guard !params.rawData.isEmpty,
              params.rawData.count <= 58,
              MKSwiftBleSDKAdopter.checkHexCharacter(params.rawData) else {
            return false
        }
        let totalLen = (params.maxIndex - params.minIndex + 1) * 2
        if params.rawData.count != totalLen {
            return false
        }
        return true
    }

    public static func fetchDeviceModeValue(_ deviceMode: MKSBSwiftDeviceMode) -> String {
        switch deviceMode {
        case .standbyMode: return "00"
        case .timingMode: return "01"
        case .periodicMode: return "02"
        case .motionMode: return "03"
        }
    }

    public static func fetchPositioningStrategyCommand(_ strategy: MKSBSwiftPositioningStrategy) -> String {
        switch strategy {
        case .wifi: return "00"
        case .ble: return "01"
        case .gps: return "02"
        case .wifiAndGps: return "03"
        case .bleAndGps: return "04"
        case .wifiAndBle: return "05"
        case .wifiAndBleAndGps: return "06"
        case .bleGps: return "07"
        }
    }

    /// 解析定时模式上报时间点
    public static func parseTimingModeReportingTimePoint(_ content: String) -> [[String: Any]] {
        guard !content.isEmpty, content.count >= 2 else { return [] }
        if content == "00" { return [] }
        let totalByte = content.count / 2
        var tempList: [[String: Any]] = []
        for i in 0..<totalByte {
            let tempString = content.bleSubstring(from: i * 2, length: 2)
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString, range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 96 {
                // 如果是 96，表示 00:00
                hour = tempValue / 4
                minuteGear = tempValue % 4
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }
        return tempList
    }

    public static func fetchTimingModeReportingTimePoint(_ dataList: [MKSBSwiftTimingModeReportingTimePointProtocol]) -> String {
        if dataList.count > 10 { return "" }
        guard !dataList.isEmpty else { return "00" }
        let len = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataList.count), byteLen: 1)
        var resultString = len
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 3 {
                return ""
            }
            let timeValue = (data.hour == 0 && data.minuteGear == 0) ? 96 : (4 * data.hour + data.minuteGear)
            let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 1)
            resultString += timeString
        }
        return resultString
    }

    /// 解析指示灯开关状态
    public static func fetchIndicatorSettings(_ content: String) -> [String: Any] {
        guard content.count >= 4 else { return [:] }
        let highBinary = MKSwiftBleSDKAdopter.binaryByhex(content.bleSubstring(from: 0, length: 2))
        let lowBinary = MKSwiftBleSDKAdopter.binaryByhex(content.bleSubstring(from: 2, length: 2))
        guard highBinary.count >= 8, lowBinary.count >= 8 else { return [:] }
        let deviceState = lowBinary.bleSubstring(from: 7, length: 1) == "1"
        let lowPower = lowBinary.bleSubstring(from: 6, length: 1) == "1"
        let charging = lowBinary.bleSubstring(from: 5, length: 1) == "1"
        let fullCharge = lowBinary.bleSubstring(from: 4, length: 1) == "1"
        let bluetoothConnection = lowBinary.bleSubstring(from: 3, length: 1) == "1"
        let networkCheck = lowBinary.bleSubstring(from: 2, length: 1) == "1"
        let inFix = lowBinary.bleSubstring(from: 1, length: 1) == "1"
        let fixSuccessful = lowBinary.bleSubstring(from: 0, length: 1) == "1"
        let failToFix = highBinary.bleSubstring(from: 7, length: 1) == "1"
        return [
            "deviceState": deviceState,
            "lowPower": lowPower,
            "charging": charging,
            "fullCharge": fullCharge,
            "bluetoothConnection": bluetoothConnection,
            "networkCheck": networkCheck,
            "inFix": inFix,
            "fixSuccessful": fixSuccessful,
            "failToFix": failToFix,
        ]
    }

    /// 指示灯开关状态指令
    public static func parseIndicatorSettingsCommand(_ params: MKSBSwiftIndicatorSettingsProtocol) -> String {
        let deviceState = params.deviceState ? "1" : "0"
        let lowPower = params.lowPower ? "1" : "0"
        let charging = params.charging ? "1" : "0"
        let fullCharge = params.fullCharge ? "1" : "0"
        let bluetoothConnection = params.bluetoothConnection ? "1" : "0"
        let networkCheck = params.networkCheck ? "1" : "0"
        let inFix = params.inFix ? "1" : "0"
        let fixSuccessful = params.fixSuccessful ? "1" : "0"
        let failToFix = params.failToFix ? "1" : "0"

        let lowString = "\(fixSuccessful)\(inFix)\(networkCheck)\(bluetoothConnection)\(fullCharge)\(charging)\(lowPower)\(deviceState)"
        let lowHex = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let highString = "0000011\(failToFix)"
        let highHex = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return highHex + lowHex
    }

    public static func fetchLRPositioningSystemString(_ system: MKSBSwiftPositioningSystem) -> String {
        switch system {
        case .gps: return "00"
        case .beidou: return "01"
        case .gpsAndBeidou: return "02"
        }
    }

    public static func fetchBluetoothFixMechanismString(_ priority: MKSBSwiftBluetoothFixMechanism) -> String {
        switch priority {
        case .timePriority: return "00"
        case .rssiPriority: return "01"
        }
    }
}
