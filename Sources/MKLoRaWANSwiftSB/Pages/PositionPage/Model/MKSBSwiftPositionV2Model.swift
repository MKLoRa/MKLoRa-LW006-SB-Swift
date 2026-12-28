//
//  MKSBSwiftPositionV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）定位策略数据源
//

import Foundation

import MKSwiftBleModule

/// Positioning Strategy 页数据模型（V2 协议，对应 OC `MKSBPositionV2Model`）
public class MKSBSwiftPositionV2Model: MKSBSwiftPositionPageModel {

    private let v2ReadQueue = DispatchQueue(label: "positioningStrategyV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.readOfflineFix() {
                self.operationFailedBlock(with: "Read Offline Fix Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public override func configOffline(_ offline: Bool,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
            if !self.configOfflineFix(offline) {
                self.operationFailedBlock(with: "Config Offline Fix Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    override func readOfflineFix() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0800", taskID: .v2ReadOfflineFixStatus, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.offline = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configOfflineFix(_ offline: Bool) -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0800",
                                                     data: offline ? "01" : "00",
                                                     taskID: .v2ConfigOfflineFixStatus,
                                                     sucBlock: {
                                                         success = true
                                                         self.v2Semaphore.signal()
                                                     }, failedBlock: { _ in
                                                         self.v2Semaphore.signal()
                                                     })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }
}
