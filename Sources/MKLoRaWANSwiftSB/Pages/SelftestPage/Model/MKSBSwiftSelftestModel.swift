//
//  MKSBSwiftSelftestModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation

/// Selftest Interface 页数据模型（对应 OC `MKSBSelftestModel`）
public class MKSBSwiftSelftestModel: NSObject {

    /// Selftest 状态 Bit7：L76C
    public var l76c = ""

    /// Selftest 状态 Bit6：三轴数据
    public var acceData = ""

    /// Selftest 状态 Bit5：Flash
    public var flash = ""

    /// 0:PCBA ok  1:PCBA error  2:PCBA not exist
    public var pcbaStatus = ""

    /// 0:Traditional GPS module 1:LoRa Cloud
    public var gpsPositioning = 0

    /// 设备工作时间 (Unit: s)
    public var workTimes = ""

    /// 蓝牙广播次数
    public var advCount = ""

    /// Flash 操作次数
    public var flashOperationCount = ""

    /// 三轴唤醒次数
    public var axisWakeupTimes = ""

    /// 蓝牙定位次数
    public var blePostionTimes = ""

    /// WiFi 定位次数
    public var wifiPostionTimes = ""

    /// GPS 定位次数
    public var gpsPostionTimes = ""

    /// LoRaWAN 发送次数
    public var loraSendCount = ""

    /// LoRaWAN发送接收功耗 (Unit: mAS)
    public var loraPowerConsumption = ""

    /// 0:Normal  1:Fault
    public var motorState = 0

    /// 0:No 1:Traditional GPS module Supported
    public var hwVersion = 0

    private let readQueue = DispatchQueue(label: "selftestQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPCBAStatus() {
                self.operationFailedBlock(with: "Read PCBA Status Error", block: failedBlock)
                return
            }
            if !self.readSelftestStatus() {
                self.operationFailedBlock(with: "Read Self Test Status Error", block: failedBlock)
                return
            }
            if !self.readGPSPositioning() {
                self.operationFailedBlock(with: "Read GPS Positioning Error", block: failedBlock)
                return
            }
            if !self.readBatteryDatas() {
                self.operationFailedBlock(with: "Read Battery Datas Error", block: failedBlock)
                return
            }
            if !self.readMotorState() {
                self.operationFailedBlock(with: "Read Motor State Error", block: failedBlock)
                return
            }
            if !self.readHardVersion() {
                self.operationFailedBlock(with: "Read Hardware Version Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readPCBAStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readPCBAStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pcbaStatus = MKSBSwiftValue.string(result?["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSelftestStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readSelftestStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let binary = self.binaryByhex(MKSBSwiftValue.string(result?["status"]))
            let binaryList = Array(binary)
            if binaryList.count > 7 {
                self.l76c = String(binaryList[7])
                self.acceData = String(binaryList[6])
                self.flash = String(binaryList[5])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGPSPositioning() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readGPSPositioning(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.gpsPositioning = MKSBSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBatteryDatas() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readBatteryInformation(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.workTimes = MKSBSwiftValue.string(result?["workTimes"])
            self.advCount = MKSBSwiftValue.string(result?["advCount"])
            self.flashOperationCount = MKSBSwiftValue.string(result?["flashOperationCount"])
            self.axisWakeupTimes = MKSBSwiftValue.string(result?["axisWakeupTimes"])
            self.blePostionTimes = MKSBSwiftValue.string(result?["blePostionTimes"])
            self.wifiPostionTimes = MKSBSwiftValue.string(result?["wifiPostionTimes"])
            self.gpsPostionTimes = MKSBSwiftValue.string(result?["gpsPostionTimes"])
            self.loraPowerConsumption = MKSBSwiftValue.string(result?["loraPowerConsumption"])
            self.loraSendCount = MKSBSwiftValue.string(result?["loraSendCount"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMotorState() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotorState(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.motorState = MKSBSwiftValue.int(result?["state"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardVersion() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readHardwareType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.hwVersion = MKSBSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func binaryByhex(_ hex: String) -> String {
        let hexDic: [Character: String] = [
            "0": "0000", "1": "0001", "2": "0010",
            "3": "0011", "4": "0100", "5": "0101",
            "6": "0110", "7": "0111", "8": "1000",
            "9": "1001", "A": "1010", "a": "1010",
            "B": "1011", "b": "1011", "C": "1100",
            "c": "1100", "D": "1101", "d": "1101",
            "E": "1110", "e": "1110", "F": "1111",
            "f": "1111",
        ]
        var binaryString = ""
        for char in hex {
            binaryString += hexDic[char] ?? ""
        }
        return binaryString
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "selftest",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
