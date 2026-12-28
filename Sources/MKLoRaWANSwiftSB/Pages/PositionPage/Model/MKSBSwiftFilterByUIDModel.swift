//
//  MKSBSwiftFilterByUIDModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-UID 过滤页数据模型（对应 OC `MKSBFilterByUIDModel`）
public class MKSBSwiftFilterByUIDModel: NSObject, MKLoRaSwiftFilterByUIDPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    public var namespaceID: String?

    public var instanceID: String?

    private let readQueue = DispatchQueue(label: "filterUIDQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readNamespaceID() {
                self.operationFailedBlock(with: "Read Namespace ID Error", block: failedBlock)
                return
            }

            if !self.readInstanceID() {
                self.operationFailedBlock(with: "Read Instance ID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configNamespaceID() {
                self.operationFailedBlock(with: "Config Namespace ID Error", block: failedBlock)
                return
            }

            if !self.configInstanceID() {
                self.operationFailedBlock(with: "Config Instance ID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByUIDStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.isOn = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByUIDStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNamespaceID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByUIDNamespaceID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.namespaceID = MKSBSwiftValue.string(result?["namespaceID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNamespaceID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByUIDNamespaceID(namespaceID ?? "", sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readInstanceID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByUIDInstanceID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.instanceID = MKSBSwiftValue.string(result?["instanceID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configInstanceID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByUIDInstanceID(instanceID ?? "", sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterUIDParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let namespace = namespaceID ?? ""
        let instance = instanceID ?? ""
        if namespace.count > 20 || instance.count > 12 || namespace.count % 2 != 0 || instance.count % 2 != 0 {
            return false
        }
        return true
    }
}
