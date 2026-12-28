//
//  MKSBSwiftFilterByMacModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by MAC 页数据模型（对应 OC `MKSBFilterByMacModel`）
public class MKSBSwiftFilterByMacModel: NSObject, MKLoRaSwiftFilterByMacPageProtocol {

    public var pageTitle: String? = ""

    /// 精准过滤
    public var match: Bool = false

    /// 反向过滤
    public var filter: Bool = false

    public var macList: [String] = []

    private let readQueue = DispatchQueue(label: "FilterByMacQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterPreciseMatch() {
                self.operationFailedBlock(with: "Read Filter Precise Match Error", block: failedBlock)
                return
            }

            if !self.readReverseFilter() {
                self.operationFailedBlock(with: "Read Reverse Filter Error", block: failedBlock)
                return
            }

            if !self.readMacList() {
                self.operationFailedBlock(with: "Read Mac List Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(macList: [String], sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(macList) {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configFilterPreciseMatch() {
                self.operationFailedBlock(with: "Config Filter Precise Match Error", block: failedBlock)
                return
            }

            if !self.configReverseFilter() {
                self.operationFailedBlock(with: "Config Reverse Filter Error", block: failedBlock)
                return
            }

            if !self.configMacList(macList) {
                self.operationFailedBlock(with: "Config Mac List Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterPreciseMatch() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByMacPreciseMatch(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.match = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterPreciseMatch() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByMacPreciseMatch(match, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReverseFilter() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByMacReverseFilter(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.filter = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReverseFilter() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByMacReverseFilter(filter, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMacList() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterMACAddressList(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.macList = result?["macList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMacList(_ list: [String]) -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterMACAddressList(list, sucBlock: {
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
            let error = NSError(domain: "FilterByMacParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams(_ macList: [String]) -> Bool {
        if macList.count > 10 {
            return false
        }
        for mac in macList {
            if mac.count % 2 != 0 || !MKValid.isStringValid(mac) || mac.count > 12
                || !mac.matchesRegex(String.isHexadecimal) {
                return false
            }
        }
        return true
    }
}
