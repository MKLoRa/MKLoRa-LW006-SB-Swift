//
//  MKSBSwiftConnectModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation
import CoreBluetooth

import MKBaseSwiftModule
import MKSwiftBleModule

/// 设备连接模型（对应 OC `MKSBConnectModel`）
public final class MKSBSwiftConnectModel {

    public static let shared = MKSBSwiftConnectModel()

    /// 设备连接的时候是否需要密码
    public private(set) var hasPassword = false

    /// 设备类型, @"00":L76  @"01":LR1110
    public private(set) var deviceType = ""

    /// 设备 mac 地址
    public private(set) var macAddress = ""

    /// 当前连接设备的蓝牙协议版本
    public private(set) var protocolVersion: MKSBSwiftProtocolVersion = .v1

    private let connectQueue = DispatchQueue(label: "com.moko.connectQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    private init() {}

    // MARK: - Public method

    /// 连接设备
    /// - Parameters:
    ///   - peripheral: 设备
    ///   - password: 密码
    ///   - deviceType: 00:LR1110    10:L76
    ///   - macAddress: macAddress
    ///   - protocolVersion: 设备蓝牙协议版本
    ///   - sucBlock: 成功回调
    ///   - failedBlock: 失败回调
    public func connectDevice(_ peripheral: CBPeripheral,
                              password: String,
                              deviceType: String,
                              macAddress: String,
                              protocolVersion: MKSBSwiftProtocolVersion,
                              sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        connectQueue.async {
            self.protocolVersion = protocolVersion
            var result: [String: Any]
            if MKValid.isStringValid(password) && password.count == 8 {
                // 有密码登录
                result = self.connectDevice(peripheral, password: password)
                self.hasPassword = true
            } else {
                // 免密登录
                result = self.connectDevice(peripheral)
                self.hasPassword = false
            }

            guard let success = result["success"] as? Bool, success else {
                self.operationFailedMsg(result["msg"] as? String, completeBlock: failedBlock)
                return
            }
            guard self.configDate() else {
                self.operationFailedMsg("Config Date Error", completeBlock: failedBlock)
                return
            }
            self.deviceType = deviceType
            self.macAddress = macAddress
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Interface

    private func connectDevice(_ peripheral: CBPeripheral, password: String) -> [String: Any] {
        var connectResult: [String: Any] = [:]
        MKSBSwiftCentralManager.shared.connectPeripheral(peripheral,
                                                         password: password,
                                                         protocolVersion: protocolVersion,
                                                         sucBlock: { _ in
            connectResult = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult = [
                "success": false,
                "msg": MKValid.safeString((error as NSError).userInfo["errorInfo"]),
            ]
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return connectResult
    }

    private func connectDevice(_ peripheral: CBPeripheral) -> [String: Any] {
        var connectResult: [String: Any] = [:]
        MKSBSwiftCentralManager.shared.connectPeripheral(peripheral,
                                                         protocolVersion: protocolVersion,
                                                         sucBlock: { _ in
            connectResult = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult = [
                "success": false,
                "msg": MKValid.safeString((error as NSError).userInfo["errorInfo"]),
            ]
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return connectResult
    }

    private func configDate() -> Bool {
        var success = false
        let recordTime = UInt32(Date().timeIntervalSince1970)
        if protocolVersion == .v2 {
            MKSBSwiftV2Interface.sb_v2_configDeviceTime(Int64(recordTime), sucBlock: {
                success = true
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        } else {
            MKSBSwiftInterface.sb_configDeviceTime(recordTime, sucBlock: {
                success = true
                self.semaphore.signal()
            }, failedBlock: { _ in
                self.semaphore.signal()
            })
        }
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedMsg(_ msg: String?, completeBlock: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            MKSBSwiftCentralManager.shared.disconnect()
            let error = NSError(domain: "connectDevice",
                                code: -999,
                                userInfo: ["errorInfo": MKValid.safeString(msg)])
            completeBlock(error)
        }
    }
}
