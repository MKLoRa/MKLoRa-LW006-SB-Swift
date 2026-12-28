//
//  MKSBSwiftLCGpsFixModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// GPS Fix（L76C）页数据模型（对应 OC `MKSBLCGpsFixModel`）
public class MKSBSwiftLCGpsFixModel: NSObject, MKLoRaSwiftLCGpsFixPageProtocol {

    /// 60 ~ 600
    public var timeout: String = ""

    /// 25 ~ 100
    public var pdop: String = ""

    /// Extrme Mode
    public var extrmeMode: Bool? = false

    private let readQueue = DispatchQueue(label: "LCGpsFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - page protocol

    public var timeoutRangeText: String {
        "60 ~ 600"
    }

    public var pdopRangeText: String {
        "25 ~ 100"
    }

    public func lcGpsFixPageSaveIcon() -> UIImage? {
        MKSBSwiftResource.icon(name: "sb_slotSaveIcon")
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.readPDOP() {
                self.operationFailedBlock(with: "Read PDOP Error", block: failedBlock)
                return
            }

            if !self.readExtrmeMode() {
                self.operationFailedBlock(with: "Read Extrme Mode Error", block: failedBlock)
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

            if !self.configPositioningTimeout() {
                self.operationFailedBlock(with: "Config Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.configPDOP() {
                self.operationFailedBlock(with: "Config PDOP Error", block: failedBlock)
                return
            }

            if !self.configExtrmeMode() {
                self.operationFailedBlock(with: "Config Extrme Mode Error", block: failedBlock)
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
        MKSBSwiftInterface.sb_readLCPositioningTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKSBSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configPositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLCPositioningTimeout(MKSBSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readPDOP() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLCPDOP(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.pdop = MKSBSwiftValue.string(result?["pdop"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configPDOP() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLCPDOP(MKSBSwiftValue.int(pdop), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readExtrmeMode() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLCGpsExtrmeModeStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.extrmeMode = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configExtrmeMode() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLCGpsExtrmeModeStatus(extrmeMode ?? false, sucBlock: {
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
            let error = NSError(domain: "LCGpsFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        true
    }
}
