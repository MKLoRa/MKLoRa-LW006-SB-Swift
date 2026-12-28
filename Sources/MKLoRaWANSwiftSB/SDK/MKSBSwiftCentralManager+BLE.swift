//
//  MKSBSwiftCentralManager+BLE.swift
//  MKLoRaWANSwiftSB
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKSBSwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let dataModel = self.parseModel(with: advertisementData, peripheral: peripheral)
            guard !dataModel.isEmpty else {
                return
            }
            DispatchQueue.main.async {
                self.delegate?.mk_sb_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_sb_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_sb_stopScan()
    }

    /// AA0D/AA20:V1  AA22:V2，广播内容一致
    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127 else {
            return [:]
        }
        guard let serviceData = advertisementData.serviceData, !serviceData.isEmpty else {
            return [:]
        }
        let uuidList = [CBUUID(string: "AA0D"), CBUUID(string: "AA20"), CBUUID(string: "AA22")]
        var matchedUUID: CBUUID?
        var contentData: Data?
        for uuid in uuidList {
            if let tempData = serviceData[uuid], tempData.count == 14 {
                matchedUUID = uuid
                contentData = tempData
                break
            }
        }
        guard let contentData = contentData else {
            return [:]
        }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(contentData)
        guard content.count >= 26 else { return [:] }

        let deviceType = content.bleSubstring(from: 0, length: 2)
        let hardModule = content.bleSubstring(from: 2, length: 2) == "01"
        let tempMac = content.bleSubstring(from: 4, length: 12).uppercased()
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                tempMac.bleSubstring(from: 0, length: 2),
                                tempMac.bleSubstring(from: 2, length: 2),
                                tempMac.bleSubstring(from: 4, length: 2),
                                tempMac.bleSubstring(from: 6, length: 2),
                                tempMac.bleSubstring(from: 8, length: 2),
                                tempMac.bleSubstring(from: 10, length: 2))

        let txPower = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 16, length: 2))
        let battery = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 18, length: 2))
        let voltage = String(format: "%.3f",
                             Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 20, length: 4))) * 0.001)

        let tempState = content.bleSubstring(from: 24, length: 2)
        let binary = MKSwiftBleSDKAdopter.binaryByhex(tempState)
        let needPassword = binary.bleSubstring(from: 0, length: 1) == "1"

        let protocolVersion = protocolVersion(with: matchedUUID, deviceType: deviceType)

        logToLocal("扫描到设备:" + content)

        var model: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "deviceType": deviceType,
            "txPower": txPower,
            "hardModule": hardModule,
            "needPassword": needPassword,
            "macAddress": macAddress,
            "voltage": voltage,
            "battery": battery,
            "protocolVersion": protocolVersion.rawValue,
        ]
        if let connectable = advertisementData.isConnectable {
            model["connectable"] = connectable
        }
        return model
    }

    /// 根据广播 UUID 和 deviceType 判断设备使用的协议版本
    private func protocolVersion(with uuid: CBUUID?, deviceType: String) -> MKSBSwiftProtocolVersion {
        // AA22 为 LW006-N，走 V2 协议
        if uuid == CBUUID(string: "AA22") {
            return .v2
        }
        if deviceType.count != 2 {
            return .v1
        }
        // 0X20:LW006-N硬件无独立GPS  0X30:LW006-N硬件有独立GPS
        let type = MKSwiftBleSDKAdopter.getDecimalWithHex(deviceType, range: NSRange(location: 0, length: 2))
        if type == 0x20 || type == 0x30 {
            return .v2
        }
        return .v1
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKSBSwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_sb_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_sb_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKSBSwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        if characteristic.uuid != CBUUID(string: "AA05") {
            // 非日志
            saveToLogData(MKSwiftBleSDKAdopter.hexStringFromData(value), appToDevice: false)
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            guard content.count >= 10 else { return }
            // V1:ED 02 CMD(1字节) LEN DATA，V2:ED 02 CMD(2字节) LEN DATA
            let location = (content.count >= 12) ? 10 : 8
            let type = content.bleSubstring(from: location, length: 2)
            NotificationCenter.default.post(name: .mk_sb_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": type])
            return
        }
        if characteristic.uuid == CBUUID(string: "AA04") {
            // 设备存储的数据
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            guard !content.isEmpty else { return }
            dataDelegate?.mk_sb_receiveStorageData(content)
            return
        }
        if characteristic.uuid == CBUUID(string: "AA05") {
            // 日志
            guard let content = String(data: value, encoding: .utf8), !content.isEmpty else { return }
            saveToLogData(content, appToDevice: false)
            logDelegate?.mk_sb_receiveLog(content)
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}
