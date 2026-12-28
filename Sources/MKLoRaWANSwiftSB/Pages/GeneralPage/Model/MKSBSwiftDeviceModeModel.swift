//
//  MKSBSwiftDeviceModeModel.swift
//  MKLoRaWANSwiftSB
//
//  Device Mode 页数据模型（对应 OC `MKSBDeviceModeModel`）
//

import UIKit

import MKLoRaSwiftCommonModule

public class MKSBSwiftDeviceModeModel: NSObject, MKLoRaSwiftDeviceModePageProtocol {

    /// 0:Standby Mode  1:Timing Mode  2:Periodic Mode  3:Motion Mode
    public var mode: Int = 0

    // MARK: - MKLoRaDeviceModePageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKSBSwiftInterface.sb_readWorkMode(sucBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            self.mode = MKSBSwiftValue.int(result?["mode"])
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        let deviceMode = MKSBSwiftDeviceMode(rawValue: mode) ?? .standbyMode
        MKSBSwiftInterface.sb_configWorkMode(deviceMode, sucBlock: {
            DispatchQueue.main.async {
                sucBlock()
            }
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func deviceModeDataList() -> [String] {
        ["Standby Mode", "Timing Mode", "Periodic Mode", "Motion Mode"]
    }

    public func deviceModeSubPageTitles() -> [String]? {
        ["Standby Mode", "Timing Mode", "Periodic Mode", "Motion Mode"]
    }

    public func deviceModeSubPageViewControllers() -> [UIViewController]? {
        let standby = MKLoRaSwiftStandbyModeController()
        standby.pageProtocol = MKSBSwiftStandbyModeModel()

        let timing = MKLoRaSwiftTimingModeController()
        timing.pageProtocol = MKSBSwiftTimingModeModel()

        let periodic = MKLoRaSwiftPeriodicModeController()
        periodic.pageProtocol = MKSBSwiftPeriodicModeModel()

        let motion = MKLoRaSwiftMotionModeController()
        motion.pageProtocol = MKSBSwiftMotionModeModel()

        return [standby, timing, periodic, motion]
    }
}
