//
//  MKSBSwiftFilterByTLMModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-TLM 过滤页数据模型（对应 OC `MKSBFilterByTLMModel`）
public class MKSBSwiftFilterByTLMModel: NSObject, MKLoRaSwiftFilterByTLMPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    /// 0:过滤所有TLM  1:过滤非加密类型TLM 2:过滤加密类型TLM
    public var tlm: Int = 0

    private let readQueue = DispatchQueue(label: "filterTLMQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readTLMVersion() {
                self.operationFailedBlock(with: "Read TLM Version Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configFilterStatus(_ isOn: Bool, sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        self.isOn = isOn
        var success = false
        MKSBSwiftInterface.sb_configFilterByTLMStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        if !success {
            operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
            return
        }
        sucBlock()
    }

    public func configTLMVersion(_ version: Int, sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        tlm = version
        var success = false
        MKSBSwiftInterface.sb_configFilterByTLMVersion(MKSBSwiftFilterByTLMVersion(rawValue: version) ?? .null, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        if !success {
            operationFailedBlock(with: "Config TLM Version Error", block: failedBlock)
            return
        }
        sucBlock()
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByTLMStatus(sucBlock: { returnData in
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

    private func readTLMVersion() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByTLMVersion(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.tlm = MKSBSwiftValue.int(result?["version"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterTLMParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
