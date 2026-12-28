//
//  MKSBSwiftCentralManager.swift
//  MKLoRaWANSwiftSB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// SB 中心管理器（对应 OC `MKSBCentralManager`）
public final class MKSBSwiftCentralManager: NSObject, MKSwiftBleCentralManagerProtocol, @unchecked Sendable {

    // MARK: - 单例

    private nonisolated(unsafe) static var _shared: MKSBSwiftCentralManager?
    private static let sharedLock = NSLock()

    public static var shared: MKSBSwiftCentralManager {
        sharedLock.lock()
        defer { sharedLock.unlock() }
        if let manager = _shared {
            return manager
        }
        let manager = MKSBSwiftCentralManager()
        _shared = manager
        return manager
    }

    /// 销毁 `MKSBSwiftCentralManager` 与 `MKSwiftBleBaseCentralManager` 单例
    public static func sharedDealloc() {
        MKSwiftBleBaseCentralManager.singleDealloc()
        sharedLock.lock()
        _shared = nil
        sharedLock.unlock()
    }

    /// 销毁 `MKSBSwiftCentralManager` 单例，并从 `MKSwiftBleBaseCentralManager` 的管理列表中移除
    public static func removeFromCentralList() {
        MKSwiftBleBaseCentralManager.shared.removeCentralManager()
        sharedLock.lock()
        _shared = nil
        sharedLock.unlock()
    }

    // MARK: - Property

    public weak var delegate: MKSBSwiftCentralManagerScanDelegate?

    public weak var dataDelegate: MKSBSwiftStorageDataDelegate?

    public weak var logDelegate: MKSBSwiftCentralManagerLogDelegate?

    /// 当前连接状态
    public internal(set) var connectStatus: MKSBSwiftCentralConnectStatus = .unknow

    /// 当前连接设备的蓝牙协议版本，默认 V1(CMD 占 1 字节)
    public internal(set) var protocolVersion: MKSBSwiftProtocolVersion = .v1

    var password = ""
    var sucBlock: ((CBPeripheral) -> Void)?
    var failedBlock: ((Error) -> Void)?

    let logName = "mk_sb_bleLog"

    // MARK: - Init

    private override init() {
        super.init()
        logToLocal("MKSBSwiftCentralManager初始化")
        MKSwiftBleBaseCentralManager.shared.configCentralManager(self)
    }

    // MARK: - Public method

    public func centralManager() -> CBCentralManager {
        MKSwiftBleBaseCentralManager.shared.centralManager
    }

    /// 当前连接的设备
    public func peripheral() -> CBPeripheral? {
        MKSwiftBleBaseCentralManager.shared.peripheral()
    }

    /// 当前蓝牙中心状态
    public func centralStatus() -> MKSBSwiftCentralManagerStatus {
        (MKSwiftBleBaseCentralManager.shared.centralStatus == .enable) ? .enable : .unable
    }

    /// 开始扫描
    public func startScan() {
        let uuidList = [CBUUID(string: "AA0D"),
                        CBUUID(string: "AA20"),
                        CBUUID(string: "AA22")]
        MKSwiftBleBaseCentralManager.shared.scanForPeripherals(withServices: uuidList, options: nil)
    }

    /// 停止扫描
    public func stopScan() {
        MKSwiftBleBaseCentralManager.shared.stopScan()
    }

    /// 连接设备
    /// - Parameters:
    ///   - peripheral: 外设
    ///   - password: 设备连接密码，8 位 ascii 码
    ///   - sucBlock: 成功回调
    ///   - failedBlock: 失败回调
    public func connectPeripheral(_ peripheral: CBPeripheral?,
                                  password: String,
                                  sucBlock: @escaping (CBPeripheral) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard let peripheral = peripheral else {
            operationFailed(MKSBSwiftError.centralManager("Connect Failed"), block: failedBlock)
            return
        }
        guard password.count == 8, MKSwiftBleSDKAdopter.asciiString(password) else {
            operationFailed(MKSBSwiftError.centralManager("The password should be 8 characters."), block: failedBlock)
            return
        }
        self.password = password
        self.sucBlock = sucBlock
        self.failedBlock = failedBlock
        connectPeripheral(peripheral, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 免密连接设备
    public func connectPeripheral(_ peripheral: CBPeripheral?,
                                  sucBlock: @escaping (CBPeripheral) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard let peripheral = peripheral else {
            operationFailed(MKSBSwiftError.centralManager("Connect Failed"), block: failedBlock)
            return
        }
        self.password = ""
        self.sucBlock = sucBlock
        self.failedBlock = failedBlock
        connectPeripheral(peripheral, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 连接设备，指定设备使用的蓝牙协议版本
    public func connectPeripheral(_ peripheral: CBPeripheral?,
                                  password: String,
                                  protocolVersion: MKSBSwiftProtocolVersion,
                                  sucBlock: @escaping (CBPeripheral) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        self.protocolVersion = protocolVersion
        connectPeripheral(peripheral, password: password, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 免密连接设备，指定设备使用的蓝牙协议版本
    public func connectPeripheral(_ peripheral: CBPeripheral?,
                                  protocolVersion: MKSBSwiftProtocolVersion,
                                  sucBlock: @escaping (CBPeripheral) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        self.protocolVersion = protocolVersion
        connectPeripheral(peripheral, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public func disconnect() {
        MKSwiftBleBaseCentralManager.shared.disconnect()
    }

    /// 开始一个与设备通信的任务（V1 协议，CMD 占 1 字节）
    public func addTaskWithTaskID(_ operationID: MKSBSwiftTaskOperationID,
                                  characteristic: CBCharacteristic?,
                                  commandData: String,
                                  successBlock: @escaping ([String: Any]) -> Void,
                                  failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateOperation(with: operationID,
                                                protocolVersion: .v1,
                                                characteristic: characteristic,
                                                commandData: commandData,
                                                successBlock: successBlock,
                                                failureBlock: failureBlock) else {
            return
        }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 开始一个读取设备特征的任务（V1 协议，CMD 占 1 字节）
    public func addReadTaskWithTaskID(_ operationID: MKSBSwiftTaskOperationID,
                                      characteristic: CBCharacteristic?,
                                      successBlock: @escaping ([String: Any]) -> Void,
                                      failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateReadOperation(with: operationID,
                                                    protocolVersion: .v1,
                                                    characteristic: characteristic,
                                                    successBlock: successBlock,
                                                    failureBlock: failureBlock) else {
            return
        }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 开始一个与设备通信的任务（V2 协议，CMD 占 2 字节）
    public func addV2TaskWithTaskID(_ operationID: MKSBSwiftTaskOperationID,
                                    characteristic: CBCharacteristic?,
                                    commandData: String,
                                    successBlock: @escaping ([String: Any]) -> Void,
                                    failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateOperation(with: operationID,
                                                protocolVersion: .v2,
                                                characteristic: characteristic,
                                                commandData: commandData,
                                                successBlock: successBlock,
                                                failureBlock: failureBlock) else {
            return
        }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 开始一个读取设备特征的任务（V2 协议，CMD 占 2 字节）
    public func addV2ReadTaskWithTaskID(_ operationID: MKSBSwiftTaskOperationID,
                                        characteristic: CBCharacteristic?,
                                        successBlock: @escaping ([String: Any]) -> Void,
                                        failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateReadOperation(with: operationID,
                                                    protocolVersion: .v2,
                                                    characteristic: characteristic,
                                                    successBlock: successBlock,
                                                    failureBlock: failureBlock) else {
            return
        }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 将一个已经创建好的通信任务加入队列
    public func addOperation(_ operation: MKSBSwiftOperation) {
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 是否监听设备存储数据
    public func notifyStorageData(_ notify: Bool) -> Bool {
        guard connectStatus == .connected,
              let peripheral = peripheral(),
              let storageDataCharacteristic = peripheral.sb_storageData else {
            return false
        }
        peripheral.setNotifyValue(notify, for: storageDataCharacteristic)
        return true
    }

    /// 是否打开日志数据监听
    public func notifyLogData(_ notify: Bool) -> Bool {
        guard connectStatus == .connected,
              let peripheral = peripheral(),
              let logCharacteristic = peripheral.sb_log else {
            return false
        }
        peripheral.setNotifyValue(notify, for: logCharacteristic)
        return true
    }

    // MARK: - 密码登录

    private func connectPeripheral(_ peripheral: CBPeripheral,
                                   sucBlock: @escaping (CBPeripheral) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        self.sucBlock = sucBlock
        self.failedBlock = failedBlock
        let sbPeripheral = MKSBSwiftPeripheral(peripheral: peripheral)
        Task { [weak self] in
            guard let self = self else { return }
            do {
                _ = try await MKSwiftBleBaseCentralManager.shared.connectDevice(sbPeripheral)
                if !self.password.isEmpty && self.password.count == 8 {
                    // 需要密码登录
                    self.logToLocal("密码登录")
                    self.sendPasswordToDevice()
                    return
                }
                // 免密登录
                self.logToLocal("免密登录")
                self.dispatchMainSafe {
                    self.connectStatus = .connected
                    NotificationCenter.default.post(name: .mk_sb_peripheralConnectStateChangedNotification, object: nil)
                    if let peripheral = MKSwiftBleBaseCentralManager.shared.peripheral() {
                        self.sucBlock?(peripheral)
                    }
                }
            } catch {
                self.operationFailed(error, block: failedBlock)
            }
        }
    }

    private func sendPasswordToDevice() {
        // V1:ed010108+密码  V2:ed01000108+密码
        var commandData = (protocolVersion == .v2) ? "ed01000108" : "ed010108"
        for char in password {
            commandData += String(format: "%1lx", char.asciiValue ?? 0)
        }
        let operation = MKSBSwiftOperation(operationID: .connectPassword, commandBlock: { [weak self] in
            guard let self = self else { return }
            self.saveToLogData(commandData, appToDevice: true)
            guard let passwordCharacteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.sb_password else {
                return
            }
            MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandData,
                                                                     characteristic: passwordCharacteristic,
                                                                     type: .withResponse)
        }, completeBlock: { [weak self] error, returnData in
            guard let self = self else { return }
            let resultDic = returnData as? [String: Any]
            if error != nil || resultDic == nil || (resultDic?["state"] as? String) != "01" {
                // 密码错误
                self.operationFailed(MKSBSwiftError.centralManager("Password Error"), block: self.failedBlock)
                return
            }
            // 密码正确
            self.dispatchMainSafe {
                self.connectStatus = .connected
                NotificationCenter.default.post(name: .mk_sb_peripheralConnectStateChangedNotification, object: nil)
                if let peripheral = MKSwiftBleBaseCentralManager.shared.peripheral() {
                    self.sucBlock?(peripheral)
                }
            }
        })
        operation.protocolVersion = protocolVersion
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    // MARK: - task method

    private func generateOperation(with operationID: MKSBSwiftTaskOperationID,
                                   protocolVersion: MKSBSwiftProtocolVersion,
                                   characteristic: CBCharacteristic?,
                                   commandData: String,
                                   successBlock: @escaping ([String: Any]) -> Void,
                                   failureBlock: @escaping (Error) -> Void) -> MKSBSwiftOperation? {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailed(MKSBSwiftError.centralManager("The current connection device is in disconnect"), block: failureBlock)
            return nil
        }
        guard !commandData.isEmpty else {
            operationFailed(MKSBSwiftError.centralManager("The data sent to the device cannot be empty"), block: failureBlock)
            return nil
        }
        guard let characteristic = characteristic else {
            operationFailed(MKSBSwiftError.centralManager("Characteristic error"), block: failureBlock)
            return nil
        }
        let operation = MKSBSwiftOperation(operationID: operationID, commandBlock: { [weak self] in
            guard let self = self else { return }
            self.saveToLogData(commandData, appToDevice: true)
            MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandData,
                                                                     characteristic: characteristic,
                                                                     type: .withResponse)
        }, completeBlock: { [weak self] error, returnData in
            guard let self = self else { return }
            if let error = error {
                self.operationFailed(error, block: failureBlock)
                return
            }
            guard let returnData = returnData else {
                self.operationFailed(MKSBSwiftError.centralManager("Request data error"), block: failureBlock)
                return
            }
            self.taskSuccess(["msg": "success", "code": "1", "result": returnData], block: successBlock)
        })
        operation.protocolVersion = protocolVersion
        return operation
    }

    private func generateReadOperation(with operationID: MKSBSwiftTaskOperationID,
                                       protocolVersion: MKSBSwiftProtocolVersion,
                                       characteristic: CBCharacteristic?,
                                       successBlock: @escaping ([String: Any]) -> Void,
                                       failureBlock: @escaping (Error) -> Void) -> MKSBSwiftOperation? {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailed(MKSBSwiftError.centralManager("The current connection device is in disconnect"), block: failureBlock)
            return nil
        }
        guard let characteristic = characteristic else {
            operationFailed(MKSBSwiftError.centralManager("Characteristic error"), block: failureBlock)
            return nil
        }
        let operation = MKSBSwiftOperation(operationID: operationID, commandBlock: {
            MKSwiftBleBaseCentralManager.shared.peripheral()?.readValue(for: characteristic)
        }, completeBlock: { [weak self] error, returnData in
            guard let self = self else { return }
            if let error = error {
                self.operationFailed(error, block: failureBlock)
                return
            }
            guard let returnData = returnData else {
                self.operationFailed(MKSBSwiftError.centralManager("Request data error"), block: failureBlock)
                return
            }
            self.taskSuccess(["msg": "success", "code": "1", "result": returnData], block: successBlock)
        })
        operation.protocolVersion = protocolVersion
        return operation
    }

    // MARK: - Private method

    private func taskSuccess(_ dic: [String: Any], block: @escaping ([String: Any]) -> Void) {
        dispatchMainSafe {
            block(dic)
        }
    }

    func operationFailed(_ error: Error, block: ((Error) -> Void)?) {
        guard let block = block else { return }
        dispatchMainSafe {
            block(error)
        }
    }

    func dispatchMainSafe(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    func saveToLogData(_ string: String, appToDevice: Bool) {
        guard !string.isEmpty else { return }
        let function = appToDevice ? "App To Device" : "Device To App"
        logToLocal("\(function)---->\(string)")
    }

    func logToLocal(_ string: String) {
        guard !string.isEmpty else { return }
        MKSwiftBleLogManager.saveData(fileName: logName, dataList: [string])
    }
}
