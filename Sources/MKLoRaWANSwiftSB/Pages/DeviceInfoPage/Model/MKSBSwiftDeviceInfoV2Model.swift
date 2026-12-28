//
//  MKSBSwiftDeviceInfoV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)设备信息数据源
//

import UIKit

import MKLoRaSwiftCommonModule

/// V2 协议设备信息页面数据模型（对应 OC `MKSBDeviceInfoV2Model`）
public class MKSBSwiftDeviceInfoV2Model: MKLoRaSwiftDeviceInfoPageProtocol {

    /// 当前展示设备信息的控制器（weak 持有），用于跳转子页面
    public weak var deviceInfoController: UIViewController?

    /// 软件版本
    public var software = ""

    /// 固件版本
    public var firmware = ""

    /// 硬件版本
    public var hardware = ""

    /// 电池电压，单位mV
    public var voltage = ""

    /// mac地址
    public var macAddress = ""

    /// 产品型号
    public var productMode = ""

    /// 厂商信息
    public var manu = ""

    private let readQueue = DispatchQueue(label: "deviceInfoV2ParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftDeviceInfoPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMacAddress() {
                self.operationFailedBlock(with: "Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlock(with: "Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlock(with: "Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlock(with: "Read hardware error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlock(with: "Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlock(with: "Read manu error", block: failedBlock)
                return
            }
            if !self.readVoltage() {
                self.operationFailedBlock(with: "Read voltage error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 三击手势，进入 Selftest 页面
    public func deviceInfoPageDidTripleTap() {
        push(MKSBSwiftSelftestController())
    }

    /// 点击 Firmware 版本行（或右侧 DFU 按钮），进入 DFU 页面
    public func deviceInfoPageShouldHandleFirmwareTap() -> Bool {
        let vc = MKLoRaSwiftUpdateController()
        vc.pageProtocol = MKSBSwiftUpdateModel()
        push(vc)
        return true
    }

    /// Debugger Mode
    public func deviceInfoPageDidSelectDebugger(withMacAddress macAddress: String) {
        let vc = MKLoRaSwiftDebuggerController()
        let debuggerModel = MKSBSwiftDebuggerModel()
        debuggerModel.macAddress = macAddress
        vc.pageProtocol = debuggerModel
        push(vc)
    }

    /// 与 OC 一致：DFU 开始后返回本页面不再读取数据
    public func deviceInfoPageShouldObserveDFUNotification() -> Bool {
        true
    }

    public func deviceInfoPageStartDfuNotificationName() -> String? {
        Notification.Name.mk_sb_startDfuProcessNotification.rawValue
    }

    // MARK: - interface

    private func readMacAddress() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readMacAddress(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.macAddress = MKSBSwiftValue.string(result?["macAddress"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceModel() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDeviceModel(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.productMode = MKSBSwiftValue.string(result?["modeID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSoftware() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readSoftware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.software = MKSBSwiftValue.string(result?["software"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardware() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readHardware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.hardware = MKSBSwiftValue.string(result?["hardware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFirmware() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readFirmware(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.firmware = MKSBSwiftValue.string(result?["firmware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readManu() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readManufacturer(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.manu = MKSBSwiftValue.string(result?["manufacturer"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVoltage() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readBatteryVoltage(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.voltage = String(MKSBSwiftValue.int(result?["voltage"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "deviceInformation",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    // MARK: - private method

    private func push(_ viewController: UIViewController) {
        currentController?.navigationController?.pushViewController(viewController, animated: true)
    }

    private var currentController: UIViewController? {
        if let deviceInfoController = deviceInfoController {
            return deviceInfoController
        }
        var top = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
            .rootViewController
        if let tabBar = top as? UITabBarController {
            top = tabBar.selectedViewController
        }
        if let navigation = top as? UINavigationController {
            top = navigation.visibleViewController
        }
        return top
    }
}
