//
//  MKSBSwiftDefines.swift
//  MKLoRaWANSwiftSB
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_sb_peripheralConnectStateChangedNotification =
        Notification.Name("mk_sb_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_sb_centralManagerStateChangedNotification =
        Notification.Name("mk_sb_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    ///
    /// 连接设备后，一分钟内没有输入密码，返回 0x01；修改密码成功返回 0x02；
    /// 设备连续三分钟没有数据通信返回 0x03；发送关机协议导致设备关机返回 0x04；设备复位返回 0x05。
    static let mk_sb_deviceDisconnectTypeNotification =
        Notification.Name("mk_sb_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备蓝牙协议版本（对应 OC `mk_sb_protocolVersion`）
public enum MKSBSwiftProtocolVersion: Int, Sendable {
    /// CMD 占 1 字节
    case v1 = 1
    /// CMD 占 2 字节，LW006 协议 v2.0.3
    case v2 = 2
}

/// 设备连接状态（对应 OC `mk_sb_centralConnectStatus`）
public enum MKSBSwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_sb_centralManagerStatus`）
public enum MKSBSwiftCentralManagerStatus: Int, Sendable {
    /// 不可用
    case unable = 0
    /// 可用状态
    case enable
}

/// 设备工作模式（对应 OC `mk_sb_deviceMode`）
public enum MKSBSwiftDeviceMode: Int, Sendable {
    /// Standby mode
    case standbyMode = 0
    /// Timing mode
    case timingMode
    /// Periodic mode
    case periodicMode
    /// Motion Mode
    case motionMode
}

/// 报警类型（对应 OC `mk_sb_alarmType`）
public enum MKSBSwiftAlarmType: Int, Sendable {
    case no = 0
    case alert
    case sos
}

/// Alert 报警触发方式（对应 OC `mk_sb_alertAlarmTriggerMode`）
public enum MKSBSwiftAlertAlarmTriggerMode: Int, Sendable {
    case singleClick = 0
    case doubleClick
    case longPressOneSecond
    case longPressTwoSeconds
    case longPressThreeSeconds
}

/// 低电档位（对应 OC `mk_sb_lowPowerPrompt`）
public enum MKSBSwiftLowPowerPrompt: Int, Sendable {
    case tenPercent = 0
    case twentyPercent
    case thirtyPercent
    case fortyPercent
    case fiftyPercent
    case sixtyPercent
}

/// 蜂鸣器声效（对应 OC `mk_sb_buzzerSoundType`）
public enum MKSBSwiftBuzzerSoundType: Int, Sendable {
    case no = 0
    case alarm
    case normal
}

/// 马达震动强度（对应 OC `mk_sb_vibrationIntensity`）
public enum MKSBSwiftVibrationIntensity: Int, Sendable {
    case no = 0
    case low
    case medium
    case high
}

/// 定位策略（对应 OC `mk_sb_positioningStrategy`）
public enum MKSBSwiftPositioningStrategy: Int, Sendable {
    case wifi = 0
    case ble
    case gps
    case wifiAndGps
    case bleAndGps
    case wifiAndBle
    case wifiAndBleAndGps
    case bleGps
}

/// 两种蓝牙过滤规则之间的关系（对应 OC `mk_sb_filterRelationship`）
public enum MKSBSwiftFilterRelationship: Int, Sendable {
    case null = 0
    case mac
    case advName
    case rawData
    case advNameAndRawData
    case macAndadvNameAndRawData
    case advNameOrRawData
}

/// TLM 过滤类型（对应 OC `mk_sb_filterByTLMVersion`）
public enum MKSBSwiftFilterByTLMVersion: Int, Sendable {
    /// Do not filter data.
    case null = 0
    /// Unencrypted TLM data.
    case version0
    /// Encrypted TLM data.
    case version1
}

/// Other 过滤条件关系（对应 OC `mk_sb_filterByOther`）
public enum MKSBSwiftFilterByOther: Int, Sendable {
    /// Filter by A condition.
    case a = 0
    /// Filter by A & B condition.
    case ab
    /// Filter by A | B condition.
    case aOrB
    /// Filter by A & B & C condition.
    case abc
    /// Filter by (A & B) | C condition.
    case abOrC
    /// Filter by A | B | C condition.
    case aOrBOrC
}

/// WIFI 定位数据格式（对应 OC `mk_sb_dataFormat`）
public enum MKSBSwiftDataFormat: Int, Sendable {
    case das = 0
    case customer
}

/// WIFI 定位机制（对应 OC `mk_sb_wifiFixMechanism`）
public enum MKSBSwiftWifiFixMechanism: Int, Sendable {
    case timePriority = 0
    case rssiPriority
}

/// PIR 设备过滤 sensor_detection_status（对应 OC `mk_sb_detectionStatus`）
public enum MKSBSwiftDetectionStatus: Int, Sendable {
    case noMotionDetected = 0
    case motionDetected
    case all
}

/// PIR 设备过滤 sensor_sensitivity（对应 OC `mk_sb_sensorSensitivity`）
public enum MKSBSwiftSensorSensitivity: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

/// PIR 设备过滤 door_status（对应 OC `mk_sb_doorStatus`）
public enum MKSBSwiftDoorStatus: Int, Sendable {
    case close = 0
    case open
    case all
}

/// PIR 设备过滤 delay_response_status（对应 OC `mk_sb_delayResponseStatus`）
public enum MKSBSwiftDelayResponseStatus: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

/// 定位系统（对应 OC `mk_sb_positioningSystem`）
public enum MKSBSwiftPositioningSystem: Int, Sendable {
    case gps = 0
    case beidou
    case gpsAndBeidou
}

/// 蓝牙扫描 PHY 模式（对应 OC `mk_sb_PHYMode`）
public enum MKSBSwiftPHYMode: Int, Sendable {
    /// 1M PHY (BLE 4.x)
    case ble4 = 0
    /// 1M PHY (BLE 5)
    case ble5
    /// 1M PHY (BLE 4.x + BLE 5)
    case ble4AndBle5
    /// Coded PHY(BLE 5)
    case codedBle5
}

/// LoRaWAN 频段（对应 OC `mk_sb_loraWanRegion`）
public enum MKSBSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case cn470
    case cn779
    case eu433
    case eu868
    case kr920
    case in865
    case us915
    case ru864
    case as923_1
    case as923_2
    case as923_3
    case as923_4
}

/// LoRaWAN 入网方式（对应 OC `mk_sb_loraWanModem`）
public enum MKSBSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_sb_loraWanMessageType`）
public enum MKSBSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// 蓝牙发射功率（对应 OC `mk_sb_txPower`）
public enum MKSBSwiftTxPower: Int, Sendable {
    /// -40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 2dBm
    case two2dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
    /// 5dBm
    case five5dBm
    /// 6dBm
    case six6dBm
    /// 7dBm
    case seven7dBm
    /// 8dBm
    case eight8dBm
}

/// 蓝牙定位机制（对应 OC `mk_sb_bluetoothFixMechanism`）
public enum MKSBSwiftBluetoothFixMechanism: Int, Sendable {
    case timePriority = 0
    case rssiPriority
}

/// GPS 定位类型（对应 OC `mk_sb_gpsPositioningType`）
public enum MKSBSwiftGpsPositioningType: Int, Sendable {
    case traditionalGpsModule = 0
    case loRaCloud
}

// MARK: - 协议

/// 指示灯开关状态（对应 OC `mk_sb_indicatorSettingsProtocol`）
public protocol MKSBSwiftIndicatorSettingsProtocol: AnyObject {
    var deviceState: Bool { get set }
    var lowPower: Bool { get set }
    var charging: Bool { get set }
    var fullCharge: Bool { get set }
    var bluetoothConnection: Bool { get set }
    var networkCheck: Bool { get set }
    var inFix: Bool { get set }
    var fixSuccessful: Bool { get set }
    var failToFix: Bool { get set }
}

/// 定时模式上报时间点（对应 OC `mk_sb_timingModeReportingTimePointProtocol`）
public protocol MKSBSwiftTimingModeReportingTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0:00   1:15   2:30   3:45
    var minuteGear: Int { get set }
}

/// 运动模式事件（对应 OC `mk_sb_motionModeEventsProtocol`）
public protocol MKSBSwiftMotionModeEventsProtocol: AnyObject {
    var notifyEventOnStart: Bool { get set }
    var fixOnStart: Bool { get set }
    var notifyEventInTrip: Bool { get set }
    var fixInTrip: Bool { get set }
    var notifyEventOnEnd: Bool { get set }
    var fixOnEnd: Bool { get set }
    var fixOnStationaryState: Bool { get set }
}

/// BLE 过滤原始数据（对应 OC `mk_sb_BLEFilterRawDataProtocol`）
public protocol MKSBSwiftBLEFilterRawDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.
    var minIndex: Int { get set }
    /// Data location to end filtering.
    var maxIndex: Int { get set }
    /// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be
    /// maxIndex-minIndex, if maxIndex=0&&minIndex=0, the item length is not checked whether it meets
    /// the requirements.MAX length:29 Bytes
    var rawData: String { get set }
}

// MARK: - Delegate

/// 扫描代理（对应 OC `mk_sb_centralManagerScanDelegate`）
public protocol MKSBSwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -55,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "LW006-N",
    ///   "deviceType": "00",           // "00":LR1110  "10":L76
    ///   "txPower": -55,               // dBm
    ///   "hardModule": false,
    ///   "needPassword": true,
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "voltage": "3.333",           // V
    ///   "battery": "100",             // battery power
    ///   "protocolVersion": 1,         // 1:V1  2:V2
    ///   "connectable": true
    /// ]
    /// ```
    func mk_sb_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKSBSwiftCentralManagerScanDelegate {

    /// 开始扫描
    func mk_sb_startScan() {}

    /// 停止扫描
    func mk_sb_stopScan() {}
}

/// 设备存储数据代理（对应 OC `mk_sb_storageDataDelegate`）
public protocol MKSBSwiftStorageDataDelegate: AnyObject {
    func mk_sb_receiveStorageData(_ content: String)
}

/// 日志代理（对应 OC `mk_sb_centralManagerLogDelegate`）
public protocol MKSBSwiftCentralManagerLogDelegate: AnyObject {
    func mk_sb_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKSBSwiftError {

    /// 中心管理器错误（domain: com.moko.MPCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.MPCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}

// MARK: - 分帧数据 key（对应 OC `mk_sb_totalNumKey` 等）

enum MKSBSwiftTaskKey {
    static let totalNum = "mk_sb_totalNumKey"
    static let totalIndex = "mk_sb_totalIndexKey"
    static let content = "mk_sb_contentKey"
}
