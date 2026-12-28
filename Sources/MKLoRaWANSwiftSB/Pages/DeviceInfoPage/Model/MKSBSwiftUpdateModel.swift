//
//  MKSBSwiftUpdateModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKLoRaSwiftCommonModule

/// DFU 升级页面数据模型（对应 OC `MKSBUpdateModel`）
public class MKSBSwiftUpdateModel: MKLoRaSwiftUpdatePageProtocol {

    public init() {}

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKSBSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKSBSwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        Notification.Name.mk_sb_startDfuProcessNotification.rawValue
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKSBSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_sb_centralDeallocNotification, object: nil)
    }
}
