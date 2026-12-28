//
//  MKSBSwiftGatewayTimePoint.swift
//  MKLoRaWANSwiftSB
//
//  蓝牙网关扫描/上报时间点与设备值(10 分钟为单位，1~144，144 表示当天 24:00)之间的转换
//

import UIKit

import MKLoRaSwiftCommonModule

enum MKSBSwiftGatewayTimePoint {

    /// 设备返回的 1~144 转换成页面展示的 hour/minuteGear
    static func timePointList(with valueList: [Int]) -> [MKLoRaSwiftScanTimePointModel] {
        var pointList: [MKLoRaSwiftScanTimePointModel] = []
        for value in valueList {
            let pointModel = MKLoRaSwiftScanTimePointModel()
            pointModel.hour = (value * 10) / 60
            pointModel.minuteGear = ((value * 10) % 60) / 10
            pointList.append(pointModel)
        }
        return pointList
    }

    /// 页面上的时间点转换成设备需要的 hex 字符串，无时间点时下发空数据
    static func timePointHexString(with pointList: [MKLoRaSwiftScanTimePointModel]) -> String {
        if pointList.isEmpty {
            return ""
        }
        var dataString = ""
        for pointModel in pointList {
            var value = ((pointModel.hour % 24) * 60 + pointModel.minuteGear * 10) / 10
            if pointModel.hour == 24 || value == 0 {
                // 0 点 0 分按照协议用 144 表示当天 24:00
                value = 144
            }
            dataString += String(format: "%02x", value)
        }
        return dataString
    }
}
