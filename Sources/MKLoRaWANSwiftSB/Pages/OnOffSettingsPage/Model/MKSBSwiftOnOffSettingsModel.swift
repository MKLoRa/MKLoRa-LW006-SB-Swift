//
//  MKSBSwiftOnOffSettingsModel.swift
//  MKLoRaWANSwiftSB
//
//  ON/OFF Settings 页数据模型（对应 OC `MKSBOnOffSettingsModel`）
//

import Foundation

public class MKSBSwiftOnOffSettingsModel: NSObject {

    /// Shut-Down Payload
    public var payload: Bool = false

    /// OFF by Button
    public var button: Bool = false

    /// Power Off
    public var powerOff: Bool = false

    /// Auto Power On
    public var powerOn: Bool = false

    let readQueue = DispatchQueue(label: "OnOffSettingsQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readShutDownPayload() {
                self.operationFailedBlock(with: "Read Shut-Down Payload Error", block: failedBlock)
                return
            }
            if !self.readOffByButton() {
                self.operationFailedBlock(with: "Read Off By Button Error", block: failedBlock)
                return
            }
            if !self.readAutoPowerOn() {
                self.operationFailedBlock(with: "Read Auto Power On Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readShutDownPayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readShutdownPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.payload = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readOffByButton() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readOffByButton(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.button = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readAutoPowerOn() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readAutoPowerOn(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.powerOn = MKSBSwiftValue.bool(result?["isOn"])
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
            let error = NSError(domain: "OnOffSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
