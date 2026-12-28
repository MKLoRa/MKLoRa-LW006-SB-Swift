//
//  MKSBSwiftAxisSettingV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)三轴设置数据源（对应 OC `MKSBAxisSettingV2Model`）
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKSBSwiftAxisSettingV2Model: MKSBSwiftAxisSettingDataModel {

    // MARK: - interface

    override func readWakeupConditions() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readThreeAxisWakeupConditions(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.wakeupThreshold = MKSBSwiftValue.string(result?["threshold"])
            self.wakeupDuration = MKSBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configWakeupConditions() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configThreeAxisWakeupConditions(Int(wakeupThreshold) ?? 0,
                                                                  duration: Int(wakeupDuration) ?? 0,
                                                                  sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readMotionConditions() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readThreeAxisMotionParameters(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.motionThreshold = MKSBSwiftValue.string(result?["threshold"])
            self.motionDuration = MKSBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configMotionConditions() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configThreeAxisMotionParameters(Int(motionThreshold) ?? 0,
                                                                  duration: Int(motionDuration) ?? 0,
                                                                  sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }
}
