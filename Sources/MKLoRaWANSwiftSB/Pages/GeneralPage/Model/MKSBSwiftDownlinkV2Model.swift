//
//  MKSBSwiftDownlinkV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)下行请求定位策略数据源（对应 OC `MKSBDownlinkV2Model`）
//

import Foundation

import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftDownlinkV2Model: MKSBSwiftDownlinkModel {

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0600", taskID: .v2ReadDownlinkPosStrategy, sucBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            self.positioningStrategy = MKSBSwiftValue.int(result?["strategy"])
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public override func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(positioningStrategy), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0600", data: value, taskID: .v2ConfigDownlinkPosStrategy, sucBlock: {
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - MKLoRaDownlinkPageProtocol optional

    public override var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+BLE", "WIFI+GPS", "BLE+GPS", "WIFI+BLE+GPS", "BLE*GPS"]
    }
}
