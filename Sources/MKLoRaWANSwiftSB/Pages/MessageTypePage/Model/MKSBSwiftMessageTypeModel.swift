//
//  MKSBSwiftMessageTypeModel.swift
//  MKLoRaWANSwiftSB
//
//  V1 协议 Message Type Settings 数据源（对应 OC `MKSBMessageTypeModel`）
//

import UIKit

import MKBaseSwiftModule

public class MKSBSwiftMessageTypeModel: NSObject {

    /// Device Information Payload Type，0:Unconfirmed 1:Confirmed
    public var deviceType: Int = 0

    /// Max Retransmission Times，页面显示 0~3，设备值为 1~4
    public var deviceMaxTimes: Int = 0

    /// Heartbeat Payload Type
    public var heartbeatType: Int = 0

    /// Max Retransmission Times
    public var heartbeatMaxTimes: Int = 0

    /// Low-Power Payload Type
    public var lowpowerType: Int = 0

    /// Max Retransmission Times
    public var lowpowerMaxTimes: Int = 0

    /// Event Payload Type
    public var eventType: Int = 0

    /// Max Retransmission Times
    public var eventMaxTimes: Int = 0

    /// GPS Limit Payload Type
    public var gpsType: Int = 0

    /// Max Retransmission Times
    public var gpsMaxTimes: Int = 0

    /// Positioning Payload Type
    public var positioningType: Int = 0

    /// Max Retransmission Times
    public var positioningMaxTimes: Int = 0

    private let readQueue = DispatchQueue(label: "MessageTypeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readDevicePayload() {
                self.operationFailedBlock(with: "Read Device Info Payload Error", block: failedBlock)
                return
            }
            if !self.readHeartbeatPayload() {
                self.operationFailedBlock(with: "Read Heartbeat Payload Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayload() {
                self.operationFailedBlock(with: "Read Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.readEventPayload() {
                self.operationFailedBlock(with: "Read Event Payload Error", block: failedBlock)
                return
            }
            if !self.readGpsPayload() {
                self.operationFailedBlock(with: "Read Gps Payload Error", block: failedBlock)
                return
            }
            if !self.readPositioningPayload() {
                self.operationFailedBlock(with: "Read Positioning Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configDevicePayload() {
                self.operationFailedBlock(with: "Config Device Info Payload Error", block: failedBlock)
                return
            }
            if !self.configHeartbeatPayload() {
                self.operationFailedBlock(with: "Config Heartbeat Payload Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPayload() {
                self.operationFailedBlock(with: "Config Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.configEventPayload() {
                self.operationFailedBlock(with: "Config Event Payload Error", block: failedBlock)
                return
            }
            if !self.configGpsPayload() {
                self.operationFailedBlock(with: "Config Gps Payload Error", block: failedBlock)
                return
            }
            if !self.configPositioningPayload() {
                self.operationFailedBlock(with: "Config Positioning Payload Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readDevicePayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readDeviceInfoPayloadData(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.deviceType = MKSBSwiftValue.int(result?["type"])
            self.deviceMaxTimes = MKSBSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevicePayload() -> Bool {
        var success = false
        let type = MKSBSwiftLoRaWANMessageType(rawValue: deviceType) ?? .unconfirmMessage
        MKSBSwiftInterface.sb_configDeviceInfoPayloadWithMessageType(type, retransmissionTimes: deviceMaxTimes + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHeartbeatPayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readHeartbeatPayloadData(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.heartbeatType = MKSBSwiftValue.int(result?["type"])
            self.heartbeatMaxTimes = MKSBSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configHeartbeatPayload() -> Bool {
        var success = false
        let type = MKSBSwiftLoRaWANMessageType(rawValue: heartbeatType) ?? .unconfirmMessage
        MKSBSwiftInterface.sb_configHeartbeatPayloadWithMessageType(type, retransmissionTimes: heartbeatMaxTimes + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLowPowerPayloadData(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.lowpowerType = MKSBSwiftValue.int(result?["type"])
            self.lowpowerMaxTimes = MKSBSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPayload() -> Bool {
        var success = false
        let type = MKSBSwiftLoRaWANMessageType(rawValue: lowpowerType) ?? .unconfirmMessage
        MKSBSwiftInterface.sb_configLowPowerPayloadWithMessageType(type, retransmissionTimes: lowpowerMaxTimes + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEventPayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readEventPayloadData(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.eventType = MKSBSwiftValue.int(result?["type"])
            self.eventMaxTimes = MKSBSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEventPayload() -> Bool {
        var success = false
        let type = MKSBSwiftLoRaWANMessageType(rawValue: eventType) ?? .unconfirmMessage
        MKSBSwiftInterface.sb_configEventPayloadWithMessageType(type, retransmissionTimes: eventMaxTimes + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGpsPayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readGPSLimitPayloadData(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.gpsType = MKSBSwiftValue.int(result?["type"])
            self.gpsMaxTimes = MKSBSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGpsPayload() -> Bool {
        var success = false
        let type = MKSBSwiftLoRaWANMessageType(rawValue: gpsType) ?? .unconfirmMessage
        MKSBSwiftInterface.sb_configGPSLimitPayloadWithMessageType(type, retransmissionTimes: gpsMaxTimes + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPositioningPayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readPositioningPayloadData(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.positioningType = MKSBSwiftValue.int(result?["type"])
            self.positioningMaxTimes = MKSBSwiftValue.int(result?["retransmissionTimes"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositioningPayload() -> Bool {
        var success = false
        let type = MKSBSwiftLoRaWANMessageType(rawValue: positioningType) ?? .unconfirmMessage
        MKSBSwiftInterface.sb_configPositioningPayloadWithMessageType(type, retransmissionTimes: positioningMaxTimes + 1, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "MessageTypeParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
