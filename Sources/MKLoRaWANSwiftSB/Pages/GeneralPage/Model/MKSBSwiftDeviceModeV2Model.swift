//
//  MKSBSwiftDeviceModeV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)工作模式数据源（对应 OC `MKSBDeviceModeV2Model`）
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftDeviceModeV2Model: MKSBSwiftDeviceModeModel {

    // MARK: - MKLoRaDeviceModePageProtocol

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftV2Interface.sb_v2_readWorkMode(sucBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            self.mode = MKSBSwiftValue.int(result?["mode"])
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public override func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftV2Interface.sb_v2_configWorkMode(mode, sucBlock: {
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// V2协议工作模式：0待机、1定期、2定时、3运动、4定时+定期
    public override func deviceModeDataList() -> [String] {
        ["Standby Mode", "Periodic Mode", "Timing Mode", "Motion Mode", "Time-Segmented Mode"]
    }

    public override func deviceModeSubPageTitles() -> [String]? {
        ["Standby Mode", "Periodic Mode", "Timing Mode", "Motion Mode", "Time-Segmented Mode"]
    }

    public override func deviceModeSubPageViewControllers() -> [UIViewController]? {
        let standby = MKLoRaSwiftStandbyModeController()
        standby.pageProtocol = MKSBSwiftStandbyModeV2Model()

        let periodic = MKLoRaSwiftPeriodicModeController()
        periodic.pageProtocol = MKSBSwiftPeriodicModeV2Model()

        let timing = MKLoRaSwiftTimingModeController()
        timing.pageProtocol = MKSBSwiftTimingModeV2Model()

        let motion = MKLoRaSwiftMotionModeController()
        motion.pageProtocol = MKSBSwiftMotionModeV2Model()

        let timeSegmented = MKLoRaSwiftTimeSegmentedController()
        timeSegmented.pageProtocol = MKSBSwiftTimeSegmentedV2Model()

        return [standby, periodic, timing, motion, timeSegmented]
    }
}
