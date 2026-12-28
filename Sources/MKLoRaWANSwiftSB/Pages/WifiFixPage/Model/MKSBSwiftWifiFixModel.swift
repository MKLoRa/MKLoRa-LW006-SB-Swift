//
//  MKSBSwiftWifiFixModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation

import MKBaseSwiftModule

/// WIFI Fix 页数据模型（对应 OC `MKSBWifiFixModel`）
public class MKSBSwiftWifiFixModel: NSObject {

    /// 1 ~ 10
    public var timeout: String = ""

    /// 1 ~ 15
    public var number: String = ""

    /// 0:DAS(Semetech)  1:Customer
    public var dataType: Int = 0

    /// 0:Time Priority 1:RSSI Priority
    public var mechanism: Int = 0

    private let readQueue = DispatchQueue(label: "wifiPositionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read positioning timeout error", block: failedBlock)
                return
            }

            if !self.readNumberOfBSSID() {
                self.operationFailedBlock(with: "Read number of BSSID error", block: failedBlock)
                return
            }

            if !self.readDataType() {
                self.operationFailedBlock(with: "Read Data Type error", block: failedBlock)
                return
            }

            if !self.readMechanism() {
                self.operationFailedBlock(with: "Read Mechanism error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configPositioningTimeout() {
                self.operationFailedBlock(with: "Config positioning timeout error", block: failedBlock)
                return
            }

            if !self.configNumberOfBSSID() {
                self.operationFailedBlock(with: "Config number of BSSID error", block: failedBlock)
                return
            }

            if !self.configDataType() {
                self.operationFailedBlock(with: "Config Data Type error", block: failedBlock)
                return
            }

            if !self.configMechanism() {
                self.operationFailedBlock(with: "Config Mechanism error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface（子类覆写）

    func readPositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readWifiPositioningTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configPositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configWifiPositioningTimeout(MKSBSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readNumberOfBSSID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readWifiNumberOfBSSID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.number = MKSBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configNumberOfBSSID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configWifiNumberOfBSSID(MKSBSwiftValue.int(number), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readDataType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readWifiDataType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.dataType = MKSBSwiftValue.int(result?["dataType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configDataType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configWifiDataType(MKSBSwiftDataFormat(rawValue: dataType) ?? .das, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readMechanism() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readWifiFixMechanism(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let value = MKSBSwiftValue.int(result?["mechanism"])
            self.mechanism = (value == 0 ? 1 : 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configMechanism() -> Bool {
        var success = false
        let value: MKSBSwiftWifiFixMechanism = (mechanism == 0 ? .rssiPriority : .timePriority)
        MKSBSwiftInterface.sb_configWifiFixMechanism(value, sucBlock: {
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
            let error = NSError(domain: "wifiPositionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func checkParams() -> Bool {
        if !MKValid.isStringValid(timeout) || MKSBSwiftValue.int(timeout) < 1 || MKSBSwiftValue.int(timeout) > 10 {
            return false
        }
        if !MKValid.isStringValid(number) || MKSBSwiftValue.int(number) < 1 || MKSBSwiftValue.int(number) > 15 {
            return false
        }
        return true
    }
}
