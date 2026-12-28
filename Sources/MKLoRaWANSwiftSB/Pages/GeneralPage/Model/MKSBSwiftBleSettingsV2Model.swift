//
//  MKSBSwiftBleSettingsV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)蓝牙广播参数数据源（对应 OC `MKSBBleSettingsV2Model`）
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKSBSwiftBleSettingsV2Model: MKSBSwiftBleSettingsModel {

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol

    public override func bleSettingsPageDidSelectChangePassword() {
        configPassword()
    }

    // MARK: - interface

    override func readAdvName() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDeviceName(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.advName = MKSBSwiftValue.string(result?["deviceName"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configAdvName() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readAdvInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readAdvInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configAdvInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configAdvInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readBroadcastTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readBroadcastTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKSBSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configBroadcastTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configBroadcastTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readNeedPassword() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readNeedPasswordStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.needPassword = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configNeedPassword() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configNeedPasswordStatus(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readTxPower() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readTxPower(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.txPower = self.fetchTxPowerIndex(MKSBSwiftValue.int(result?["txPower"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configTxPower() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configTxPower(fetchTxPowerValue(txPower), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    /// 设备返回的dBm值转成页面下标
    func fetchTxPowerIndex(_ txPower: Int) -> Int {
        let values = [-40, -20, -16, -12, -8, -4, 0, 2, 3, 4, 5, 6, 7, 8]
        guard let index = values.firstIndex(of: txPower) else {
            return 5
        }
        return index
    }

    /// 页面下标转成设备需要的dBm值
    func fetchTxPowerValue(_ index: Int) -> Int {
        let values = [-40, -20, -16, -12, -8, -4, 0, 2, 3, 4, 5, 6, 7, 8]
        guard index >= 0, index < values.count else {
            return -4
        }
        return values[index]
    }
}
