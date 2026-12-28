//
//  MKSBSwiftOnOffSettingsV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)ON/OFF Settings数据源（对应 OC `MKSBOnOffSettingsV2Model`）
//

import Foundation

public class MKSBSwiftOnOffSettingsV2Model: MKSBSwiftOnOffSettingsModel {

    // MARK: - interface

    override func readShutDownPayload() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readShutdownPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.payload = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readOffByButton() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readOffByButtonStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.button = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readAutoPowerOn() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readAutoPowerOnStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.powerOn = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }
}
