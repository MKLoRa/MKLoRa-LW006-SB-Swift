//
//  MKSBSwiftDownlinkModel.swift
//  MKLoRaWANSwiftSB
//
//  下行请求定位策略数据源（对应 OC `MKSBDownlinkModel`）
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKSBSwiftDownlinkModel: NSObject, MKLoRaSwiftDownlinkPageProtocol {

    public var positioningStrategy: Int = 0

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftInterface.sb_readDownlinkPositioningStrategy(sucBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            self.positioningStrategy = MKSBSwiftValue.int(result?["strategy"])
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        let strategy = MKSBSwiftPositioningStrategy(rawValue: positioningStrategy) ?? .wifi
        MKSBSwiftInterface.sb_configDownlinkPositioningStrategy(strategy, sucBlock: {
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }
}
