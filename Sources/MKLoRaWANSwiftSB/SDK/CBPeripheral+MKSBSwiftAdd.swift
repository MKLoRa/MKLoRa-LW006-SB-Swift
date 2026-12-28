//
//  CBPeripheral+MKSBSwiftAdd.swift
//  MKLoRaWANSwiftSB
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var sb_manufacturerKey: UInt8 = 0
private var sb_deviceModelKey: UInt8 = 0
private var sb_hardwareKey: UInt8 = 0
private var sb_softwareKey: UInt8 = 0
private var sb_firmwareKey: UInt8 = 0

private var sb_passwordKey: UInt8 = 0
private var sb_disconnectTypeKey: UInt8 = 0
private var sb_customKey: UInt8 = 0
private var sb_storageDataKey: UInt8 = 0
private var sb_logKey: UInt8 = 0

private var sb_passwordNotifySuccessKey: UInt8 = 0
private var sb_disconnectTypeNotifySuccessKey: UInt8 = 0
private var sb_customNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral 特征管理

public extension CBPeripheral {

    // MARK: - 特征读取

    /// 厂商信息（R）
    var sb_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号（R）
    var sb_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_deviceModelKey) as? CBCharacteristic
    }

    /// 硬件版本（R）
    var sb_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本（R）
    var sb_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_softwareKey) as? CBCharacteristic
    }

    /// 固件版本（R）
    var sb_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_firmwareKey) as? CBCharacteristic
    }

    /// 密码特征（W/N）
    var sb_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var sb_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_disconnectTypeKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var sb_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_customKey) as? CBCharacteristic
    }

    /// 设备存储的数据（N）
    var sb_storageData: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_storageDataKey) as? CBCharacteristic
    }

    /// 日志特征（N）
    var sb_log: CBCharacteristic? {
        objc_getAssociatedObject(self, &sb_logKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func sb_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &sb_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &sb_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &sb_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &sb_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &sb_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &sb_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &sb_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &sb_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA04"):
                    objc_setAssociatedObject(self, &sb_storageDataKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "AA05"):
                    objc_setAssociatedObject(self, &sb_logKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func sb_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &sb_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &sb_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &sb_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func sb_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &sb_customNotifySuccessKey) as? Bool) ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &sb_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &sb_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        guard customSuccess, passwordSuccess, disconnectTypeSuccess else {
            return false
        }
        guard sb_manufacturer != nil,
              sb_deviceModel != nil,
              sb_hardware != nil,
              sb_software != nil,
              sb_firmware != nil else {
            return false
        }
        guard sb_password != nil,
              sb_disconnectType != nil,
              sb_custom != nil,
              sb_log != nil,
              sb_storageData != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func sb_setNil() {
        objc_setAssociatedObject(self, &sb_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &sb_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_storageDataKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_logKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &sb_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &sb_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
