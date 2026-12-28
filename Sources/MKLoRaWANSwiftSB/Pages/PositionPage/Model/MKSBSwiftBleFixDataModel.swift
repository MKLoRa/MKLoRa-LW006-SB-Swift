//
//  MKSBSwiftBleFixDataModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Bluetooth Fix 页数据模型（对应 OC `MKSBBleFixDataModel`）
public class MKSBSwiftBleFixDataModel: NSObject, MKLoRaSwiftBleFixPageProtocol {

    /// 导航栏标题
    public var pageTitle: String? = "Bluetooth Fix"

    /// 1~10
    public var timeout: String = ""

    /// 1~15
    public var number: String = ""

    /// 0:Time Priority, 1:Rssi Priority.
    public var priority: Int = 0

    /// 0:1M PHY (BLE 4.x) 1:1M PHY (BLE 5) 2:1M PHY(BLE4.x+BLE5) 3:Coded PHY(BLE 5)
    public var phy: Int = 0

    /// -127~0
    public var rssi: Int = 0

    /// 0:Null 1:Only MAC 2:Only ADV Name 3:Only Raw Data
    /// 4:ADV Name & Raw Data 5:MAC & ADV Name & Raw Data 6:ADV Name | Raw Data
    public var relationship: Int = 0

    private let readQueue = DispatchQueue(label: "BleFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - page data list

    public func priorityDataList() -> [String] {
        ["Time Priority", "RSSI Priority"]
    }

    public func phyDataList() -> [String] {
        ["1M PHY (BLE 4.x)",
         "1M PHY (BLE 5)",
         "1M PHY(BLE4.x+BLE5)",
         "Coded PHY(BLE 5)"]
    }

    public func relationshipDataList() -> [String] {
        ["Null",
         "Only MAC",
         "Only ADV Name",
         "Only Raw Data",
         "ADV Name & Raw Data",
         "MAC & ADV Name & Raw Data",
         "ADV Name | Raw Data"]
    }

    // MARK: - interface

    public func timeoutTextFieldValueChanged(_ value: String) {
        timeout = value
    }

    public func numberOfMACTextFieldValueChanged(_ value: String) {
        number = value
    }

    public func priorityChanged(_ dataListIndex: Int) {
        priority = dataListIndex
    }

    public func phyChanged(_ dataListIndex: Int) {
        phy = dataListIndex
    }

    public func rssiSliderValueChanged(_ value: Int) {
        rssi = value
    }

    public func relationshipChanged(_ dataListIndex: Int) {
        relationship = dataListIndex
    }

    public func bleFixPagePushFilterByMac(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByMacController()
        let model = MKSBSwiftFilterByMacModel()
        model.pageTitle = "Filter by MAC"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByAdvName(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByAdvNameController()
        let model = MKSBSwiftFilterByAdvNameModel()
        model.pageTitle = "Filter by ADV Name"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func bleFixPagePushFilterByRawData(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByRawDataController()
        vc.pageProtocol = MKSBSwiftFilterByRawDataModel()
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - section5 payload contents（SB 不支持）

    public func hasPayloadContentsSection() -> Bool {
        false
    }

    public func payloadContentsTitle() -> String? {
        ""
    }

    // MARK: - 核心

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBlePositioningTimeout() {
                self.operationFailedBlock(with: "Read Timeout Error", block: failedBlock)
                return
            }

            if !self.readBlePositioningMac() {
                self.operationFailedBlock(with: "Read Number Error", block: failedBlock)
                return
            }

            if !self.readBlePriority() {
                self.operationFailedBlock(with: "Read Ble Priority Error", block: failedBlock)
                return
            }

            if !self.readFilterRssi() {
                self.operationFailedBlock(with: "Read Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.readPHYMode() {
                self.operationFailedBlock(with: "Read PHY Mode Error", block: failedBlock)
                return
            }

            if !self.readFilterRelationship() {
                self.operationFailedBlock(with: "Read Filter Relationship Error", block: failedBlock)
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

            if !self.configBlePositioningTimeout() {
                self.operationFailedBlock(with: "Config Timeout Error", block: failedBlock)
                return
            }

            if !self.configBlePositioningMac() {
                self.operationFailedBlock(with: "Config Number Error", block: failedBlock)
                return
            }

            if !self.configBlePriority() {
                self.operationFailedBlock(with: "Config Ble Priority Error", block: failedBlock)
                return
            }

            if !self.configFilterRssi() {
                self.operationFailedBlock(with: "Config Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.configPHYMode() {
                self.operationFailedBlock(with: "Config PHY Mode Error", block: failedBlock)
                return
            }

            if !self.configFilterRelationship() {
                self.operationFailedBlock(with: "Config Filter Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface（子类覆写）

    func readBlePositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readBlePositioningTimeout(sucBlock: { returnData in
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

    func configBlePositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configBlePositioningTimeout(MKSBSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readBlePositioningMac() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readBlePositioningNumberOfMac(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.number = MKSBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configBlePositioningMac() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configBlePositioningNumberOfMac(MKSBSwiftValue.int(number), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readBlePriority() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readBluetoothFixMechanism(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let value = MKSBSwiftValue.int(result?["priority"])
            self.priority = (value == 0 ? 1 : 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configBlePriority() -> Bool {
        var success = false
        let mechanism: MKSBSwiftBluetoothFixMechanism = (priority == 1 ? .timePriority : .rssiPriority)
        MKSBSwiftInterface.sb_configBluetoothFixMechanism(mechanism, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readFilterRssi() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readRssiFilterValue(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.rssi = MKSBSwiftValue.int(result?["rssi"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configFilterRssi() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configRssiFilterValue(rssi, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readPHYMode() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readScanningPHYType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.phy = MKSBSwiftValue.int(result?["phyType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configPHYMode() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configScanningPHYType(MKSBSwiftPHYMode(rawValue: phy) ?? .ble4, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readFilterRelationship() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterRelationship(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.relationship = MKSBSwiftValue.int(result?["relationship"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configFilterRelationship() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterRelationship(MKSBSwiftFilterRelationship(rawValue: relationship) ?? .null, sucBlock: {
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
            let error = NSError(domain: "BleFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || MKSBSwiftValue.int(timeout) < 1 || MKSBSwiftValue.int(timeout) > 10 {
            return false
        }
        if !MKValid.isStringValid(number) || MKSBSwiftValue.int(number) < 1 || MKSBSwiftValue.int(number) > 15 {
            return false
        }
        if rssi < -127 || rssi > 0 {
            return false
        }
        return true
    }
}
