//
//  MKSBSwiftBleSettingsModel.swift
//  MKLoRaWANSwiftSB
//
//  Bluetooth Settings 页数据模型（对应 OC `MKSBBleSettingsModel`）
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKSBSwiftBleSettingsModel: NSObject, MKLoRaSwiftBleSettingsPageProtocol {

    /// ADV Name
    public var advName: String = ""

    public var interval: String = ""

    public var timeout: String = ""

    public var needPassword: Bool = false

    /// 本模块无 Beacon Mode，保留属性以满足基础库协议，默认 false
    public var beaconMode: Bool = false

    /*
     0,   //RadioTxPower:-40dBm
     1,   //-20dBm
     2,   //-16dBm
     3,   //-12dBm
     4,    //-8dBm
     5,    //-4dBm
     6,       //0dBm
     7,     //2dBm
     8,       //3dBm
     9,       //4dBm
     10,      //5dBm
     11,     //6dBm
     12,     //7dBm
     13,     //8dBm
     */
    public var txPower: Int = 0

    /// Change Password 弹窗所需的控制器（weak 持有）
    public weak var settingsController: UIViewController?

    let readQueue = DispatchQueue(label: "BleSettingsQueue")

    let semaphore = DispatchSemaphore(value: 0)

    var passwordAsciiStr: String = ""

    var confirmAsciiStr: String = ""

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAdvName() {
                self.operationFailedBlock(with: "Read Device Name Error", block: failedBlock)
                return
            }
            if !self.readAdvInterval() {
                self.operationFailedBlock(with: "Read Adv interval Error", block: failedBlock)
                return
            }
            if !self.readBroadcastTimeout() {
                self.operationFailedBlock(with: "Read Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.readNeedPassword() {
                self.operationFailedBlock(with: "Read Need Password Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlock(with: "Read Tx Power Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAdvName() {
                self.operationFailedBlock(with: "Config Device Name Error", block: failedBlock)
                return
            }
            if !self.configAdvInterval() {
                self.operationFailedBlock(with: "Config Adv interval Error", block: failedBlock)
                return
            }
            if !self.configBroadcastTimeout() {
                self.operationFailedBlock(with: "Config Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.configNeedPassword() {
                self.operationFailedBlock(with: "Config Need Password Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlock(with: "Config Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol optional

    /// 本模块不支持 Beacon Mode
    public var bleSettingsPageHideBeaconMode: Bool {
        true
    }

    /// 是否通过密码登录
    public var hasLoginPassword: Bool {
        MKSBSwiftConnectModel.shared.hasPassword
    }

    public func bleSettingsPageTxPowerValues() -> [String] {
        ["-40dBm", "-20dBm", "-16dBm", "-12dBm", "-8dBm", "-4dBm",
         "0dBm", "2dBm", "3dBm", "4dBm", "5dBm", "6dBm", "7dBm", "8dBm"]
    }

    public func bleSettingsPageAdvIntervalPlaceholder() -> String? {
        "1 ~ 100"
    }

    public func bleSettingsPageDidSelectChangePassword() {
        configPassword()
    }

    // MARK: - interface

    func readAdvName() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readDeviceName(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.advName = MKSBSwiftValue.string(result?["deviceName"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configAdvName() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readAdvInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readAdvInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configAdvInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configAdvInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readBroadcastTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readBroadcastTimeout(sucBlock: { returnData in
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

    func configBroadcastTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configBroadcastTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readNeedPassword() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readConnectationNeedPassword(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.needPassword = MKSBSwiftValue.bool(result?["need"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configNeedPassword() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configNeedPassword(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readTxPower() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readTxPower(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.txPower = self.fetchTxPowerValueString(MKSBSwiftValue.string(result?["txPower"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configTxPower() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configTxPower(MKSBSwiftTxPower(rawValue: txPower) ?? .neg4dBm, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    func configPassword() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            Task { @MainActor in
                self?.setPasswordToDevice()
            }
        })
        let passwordField = MKSwiftAlertViewTextField(textValue: "",
                                                      placeholder: "Enter new password",
                                                      textFieldType: .normal,
                                                      maxLength: 8,
                                                      handler: { [weak self] text in
                                                          guard let self = self else { return }
                                                          self.passwordAsciiStr = text
                                                      })

        let confirmField = MKSwiftAlertViewTextField(textValue: "",
                                                     placeholder: "Enter new password again",
                                                     textFieldType: .normal,
                                                     maxLength: 8,
                                                     handler: { [weak self] text in
                                                         guard let self = self else { return }
                                                         self.confirmAsciiStr = text
                                                     })

        let msg = "Note:The password should be 8 characters."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(title: "Change Password",
                            message: msg,
                            notificationName: "mk_sb_needDismissAlert")
    }

    @MainActor
    func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmpassword = confirmAsciiStr
        guard let settingView = settingsController?.view else { return }
        if !MKValid.isStringValid(password)
            || !MKValid.isStringValid(confirmpassword)
            || password.count != 8
            || confirmpassword.count != 8 {
            settingView.showCentralToast("The password should be 8 characters.Please try again.")
            return
        }
        if password != confirmpassword {
            settingView.showCentralToast("Password do not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: settingView, isPenetration: false)
        MKSBSwiftInterface.sb_configPassword(password, sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        if advName.count > 16 {
            return false
        }
        guard MKValid.isStringValid(timeout), let timeoutValue = Int(timeout),
              timeoutValue >= 1, timeoutValue <= 60 else {
            return false
        }
        guard MKValid.isStringValid(interval), let intervalValue = Int(interval),
              intervalValue >= 1, intervalValue <= 100 else {
            return false
        }
        return true
    }

    /// 设备返回的dBm值转成页面下标
    func fetchTxPowerValueString(_ txPower: String) -> Int {
        switch txPower {
        case "-40dBm": return 0
        case "-20dBm": return 1
        case "-16dBm": return 2
        case "-12dBm": return 3
        case "-8dBm": return 4
        case "-4dBm": return 5
        case "0dBm": return 6
        case "2dBm": return 7
        case "3dBm": return 8
        case "4dBm": return 9
        case "5dBm": return 10
        case "6dBm": return 11
        case "7dBm": return 12
        case "8dBm": return 13
        default: return 5
        }
    }
}
