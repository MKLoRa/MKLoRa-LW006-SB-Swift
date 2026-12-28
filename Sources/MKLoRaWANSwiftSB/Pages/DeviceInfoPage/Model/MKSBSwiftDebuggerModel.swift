//
//  MKSBSwiftDebuggerModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation

import MKLoRaSwiftCommonModule

/// Debugger Mode 页面数据模型（对应 OC `MKSBDebuggerModel`）
public class MKSBSwiftDebuggerModel: NSObject, MKLoRaSwiftDebuggerPageProtocol {

    /// 设备mac地址，由控制器赋值
    public var macAddress = ""

    private var logBlock: ((String) -> Void)?

    private let databaseName = "MKSBLogDB"

    private let tableName = "MKSBLogDataTable"

    // MARK: - MKLoRaSwiftDebuggerPageProtocol

    /// 设备连接状态，由 CentralManager 实时提供
    public var isDeviceConnected: Bool {
        MKSBSwiftCentralManager.shared.connectStatus == .connected
    }

    public func fetchLogData(sucBlock: @escaping ([[String: Any]]) -> Void,
                             failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.readLocalLogs(macAddress: macAddress,
                                                    databaseName: databaseName,
                                                    tableName: tableName,
                                                    sucBlock: { logList in
                                                        sucBlock(logList.map { $0 as [String: Any] })
                                                    },
                                                    failedBlock: failedBlock)
    }

    public func deleteAllLogs(sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.deleteDatas(macAddress: macAddress,
                                                  databaseName: databaseName,
                                                  tableName: tableName,
                                                  sucBlock: sucBlock,
                                                  failedBlock: failedBlock)
    }

    public func insertLogDatas(_ logList: [[String: Any]],
                               macAddress: String,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.insertLogDatas(logList,
                                                     macAddress: macAddress,
                                                     databaseName: databaseName,
                                                     tableName: tableName,
                                                     sucBlock: sucBlock,
                                                     failedBlock: failedBlock)
    }

    public func startDebuggerMode(logBlock: @escaping (String) -> Void) {
        self.logBlock = logBlock
        MKSBSwiftCentralManager.shared.logDelegate = self
        _ = MKSBSwiftCentralManager.shared.notifyLogData(true)
    }

    public func stopDebuggerMode() {
        logBlock = nil
        _ = MKSBSwiftCentralManager.shared.notifyLogData(false)
    }

    // MARK: - MKLoRaSwiftDebuggerPageProtocol optional

    public func debuggerModeStartNotificationName() -> String? {
        Notification.Name.mk_sb_startDebuggerMode.rawValue
    }

    public func debuggerModeStopNotificationName() -> String? {
        Notification.Name.mk_sb_stopDebuggerMode.rawValue
    }

    public func popToRootViewControllerNotificationName() -> String? {
        Notification.Name.mk_sb_popToRootViewControllerNotification.rawValue
    }

    public func peripheralConnectStateChangedNotificationName() -> String? {
        Notification.Name.mk_sb_peripheralConnectStateChangedNotification.rawValue
    }
}

// MARK: - MKSBSwiftCentralManagerLogDelegate
extension MKSBSwiftDebuggerModel: MKSBSwiftCentralManagerLogDelegate {

    public func mk_sb_receiveLog(_ deviceLog: String) {
        guard let logBlock = logBlock, !deviceLog.isEmpty else { return }
        logBlock(deviceLog)
    }
}
