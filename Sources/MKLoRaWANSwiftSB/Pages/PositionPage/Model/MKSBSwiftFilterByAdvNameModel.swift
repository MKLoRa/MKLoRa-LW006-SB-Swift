//
//  MKSBSwiftFilterByAdvNameModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by ADV Name 页数据模型（对应 OC `MKSBFilterByAdvNameModel`）
public class MKSBSwiftFilterByAdvNameModel: NSObject, MKLoRaSwiftFilterByAdvNamePageProtocol {

    public var pageTitle: String? = ""

    /// 精准过滤
    public var match: Bool = false

    /// 反向过滤
    public var filter: Bool = false

    public var nameList: [String] = []

    private let readQueue = DispatchQueue(label: "FilterByAdvNameQueue")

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

            if !self.readAdvNameList() {
                self.operationFailedBlock(with: "Read Adv Name List Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(nameList: [String], sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(nameList) {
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

            if !self.configAdvNameList(nameList) {
                self.operationFailedBlock(with: "Config Adv Name List Error", block: failedBlock)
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
        MKSBSwiftInterface.sb_readFilterByAdvNamePreciseMatch(sucBlock: { returnData in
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
        MKSBSwiftInterface.sb_configFilterByAdvNamePreciseMatch(match, sucBlock: {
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
        MKSBSwiftInterface.sb_readFilterByAdvNameReverseFilter(sucBlock: { returnData in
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
        MKSBSwiftInterface.sb_configFilterByAdvNameReverseFilter(filter, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvNameList() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterAdvNameList(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.nameList = result?["nameList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvNameList(_ list: [String]) -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterAdvNameList(list, sucBlock: {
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
            let error = NSError(domain: "FilterByAdvNameParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams(_ nameList: [String]) -> Bool {
        if nameList.count > 10 {
            return false
        }
        for name in nameList {
            if !MKValid.isStringValid(name) || name.count > 20 {
                return false
            }
        }
        return true
    }
}
