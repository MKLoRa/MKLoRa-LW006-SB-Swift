//
//  MKSBSwiftAlarmFunctionModel.swift
//  MKLoRaWANSwiftSB
//
//  报警功能数据源（对应 OC `MKSBAlarmFunctionModel`）
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKSBSwiftAlarmFunctionModel: NSObject, MKLoRaSwiftAlarmFunctionPageProtocol {

    /// 0:No  1:Alert  2:SOS
    public var alarmType: Int = 0

    public var exitTime: String = ""

    public var alertAlarmSettingsProtocol: MKLoRaSwiftAlertAlarmSettingsPageProtocol? {
        MKSBSwiftAlertAlarmSettingsModel()
    }

    public var sosAlarmSettingsProtocol: MKLoRaSwiftSosAlarmSettingsPageProtocol? {
        MKSBSwiftSosAlarmSettingsModel()
    }

    let readQueue = DispatchQueue(label: "AlarmFunctionQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAlarmType() {
                self.operationFailedBlock(with: "Read Alarm Type Error", block: failedBlock)
                return
            }
            if !self.readExitAlarmType() {
                self.operationFailedBlock(with: "Read Exit Alarm Type Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAlarmType() {
                self.operationFailedBlock(with: "Config Alarm Type Error", block: failedBlock)
                return
            }
            if !self.configExitAlarmType() {
                self.operationFailedBlock(with: "Config Exit Alarm Type Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readAlarmType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readAlarmType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.alarmType = MKSBSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configAlarmType() -> Bool {
        var success = false
        let type = MKSBSwiftAlarmType(rawValue: alarmType) ?? .no
        MKSBSwiftInterface.sb_configAlarmType(type, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readExitAlarmType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readExitAlarmTypeTime(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.exitTime = MKSBSwiftValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configExitAlarmType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configExitAlarmTypeTime(Int(exitTime) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "AlarmFunctionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func checkParams() -> Bool {
        guard MKValid.isStringValid(exitTime), let time = Int(exitTime), time >= 5, time <= 15 else {
            return false
        }
        return true
    }
}
