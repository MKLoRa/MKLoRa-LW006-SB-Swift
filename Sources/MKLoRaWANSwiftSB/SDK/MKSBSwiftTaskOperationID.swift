//
//  MKSBSwiftTaskOperationID.swift
//  MKLoRaWANSwiftSB
//

import Foundation

/// 通信任务 ID（对应 OC `mk_sb_taskOperationID`）
public enum MKSBSwiftTaskOperationID: Int, Sendable {

    case `default` = 0

    // MARK: - Read
    case readDeviceModel // 读取产品型号
    case readFirmware // 读取固件版本
    case readHardware // 读取硬件类型
    case readSoftware // 读取软件版本
    case readManufacturer // 读取厂商信息
    case readDeviceType // 读取产品类型

    // MARK: - 系统参数读取
    case readTimeZone // 读取时区
    case readMacAddress // 读取mac地址
    case readSelftestStatus // 读取自检故障原因
    case readPCBAStatus // 读取产测状态
    case readBatteryVoltage // 读取电池电量
    case readWorkMode // 读取工作模式
    case readShutdownPayloadStatus // 读取关机信息上报状态
    case readOffByButton // 读取按键关机功能开关
    case readLowPowerPayloadStatus // 读取低电触发心跳开关状态
    case readLowPowerPrompt // 读取低电百分比
    case readHeartbeatInterval // 读取设备心跳间隔
    case readThreeAxisWakeupConditions // 读取三轴唤醒条件
    case readThreeAxisMotionParameters // 读取运动检测判断条件
    case readBuzzerSoundType // 读取蜂鸣器声效选择
    case readVibrationIntensity // 读取马达震动强度
    case readMotorState // 读取马达异常状态
    case readIndicatorSettings // 读取指示灯开关状态
    case readBatteryInformation // 读取电池电量消耗
    case readAutoPowerOn // 读取充电自动开机开关
    case readHardwareType // 读取硬件版本

    // MARK: - 蓝牙参数读取
    case readConnectationNeedPassword // 读取连接是否需要密码
    case readPassword // 读取连接密码
    case readBroadcastTimeout // 读取蓝牙广播超时时间
    case readTxPower // 读取蓝牙TX Power
    case readDeviceName // 读取广播名称
    case readAdvInterval // 读取广播间隔

    // MARK: - 模式相关参数读取
    case readStandbyModePositioningStrategy // 读取待机模式定位策略
    case readPeriodicModePositioningStrategy // 读取定期模式定位策略
    case readPeriodicModeReportInterval // 读取定期模式上报间隔
    case readTimingModePositioningStrategy // 读取定时模式定位策略
    case readTimingModeReportingTimePoint // 读取定时模式时间点
    case readMotionModeEvents // 读取运动模式事件
    case readMotionModeNumberOfFixOnStart // 读取运动开始定位上报次数
    case readMotionModePosStrategyOnStart // 读取运动开始定位策略
    case readMotionModeReportIntervalInTrip // 读取运动中定位间隔
    case readMotionModePosStrategyInTrip // 读取运动中定位策略
    case readMotionModeTripEndTimeout // 读取运动结束判断时间
    case readMotionModeNumberOfFixOnEnd // 读取运动结束定位次数
    case readMotionModeReportIntervalOnEnd // 读取运动结束定位间隔
    case readMotionModePosStrategyOnEnd // 读取运动结束定位策略
    case readMotionModePosStrategyOnStationary // 读取静止状态下的定位策略
    case readMotionModeReportIntervalOnStationary // 读取静止状态下的定位间隔
    case readDownlinkForPositioningStrategy // 读取下行请求定位策略

    // MARK: - 蓝牙扫描过滤参数读取
    case readScanningPHYType // 读取蓝牙扫描PHY选择
    case readRssiFilterValue // 读取RSSI过滤规则
    case readFilterRelationship // 读取广播内容过滤逻辑
    case readFilterByMacPreciseMatch // 读取精准过滤MAC开关
    case readFilterByMacReverseFilter // 读取反向过滤MAC开关
    case readFilterMACAddressList // 读取MAC过滤列表
    case readFilterByAdvNamePreciseMatch // 读取精准过滤ADV Name开关
    case readFilterByAdvNameReverseFilter // 读取反向过滤ADV Name开关
    case readFilterAdvNameList // 读取ADV Name过滤列表
    case readFilterTypeStatus // 读取过滤设备类型开关
    case readFilterByBeaconStatus // 读取iBeacon类型过滤开关
    case readFilterByBeaconMajorRange // 读取iBeacon类型Major范围
    case readFilterByBeaconMinorRange // 读取iBeacon类型Minor范围
    case readFilterByBeaconUUID // 读取iBeacon类型UUID
    case readFilterByUIDStatus // 读取UID类型过滤开关
    case readFilterByUIDNamespaceID // 读取UID类型过滤的Namespace ID
    case readFilterByUIDInstanceID // 读取UID类型过滤的Instance ID
    case readFilterByURLStatus // 读取URL类型过滤开关
    case readFilterByURLContent // 读取URL过滤的内容
    case readFilterByTLMStatus // 读取TLM过滤开关
    case readFilterByTLMVersion // 读取TLM过滤类型
    case readFilterByBXPBeaconStatus // 读取BXP-iBeacon类型过滤开关
    case readFilterByBXPBeaconMajorRange // 读取BXP-iBeacon类型Major范围
    case readFilterByBXPBeaconMinorRange // 读取BXP-iBeacon类型Minor范围
    case readFilterByBXPBeaconUUID // 读取BXP-iBeacon类型UUID
    case readBXPButtonFilterStatus // 读取BXP-Button过滤条件开关
    case readBXPButtonAlarmFilterStatus // 读取BXP-Button报警过滤开关
    case readFilterByBXPTagIDStatus // 读取BXP-TagID类型开关
    case readPreciseMatchTagIDStatus // 读取BXP-TagID类型精准过滤tagID开关
    case readReverseFilterTagIDStatus // 读取BXP-TagID类型反向过滤tagID开关
    case readFilterBXPTagIDList // 读取BXP-TagID过滤规则
    case readFilterByPirStatus // 读取PIR过滤开关
    case readFilterByPirDetectionStatus // 读取PIR设备过滤sensor_detection_status
    case readFilterByPirSensorSensitivity // 读取PIR设备过滤sensor_sensitivity
    case readFilterByPirDoorStatus // 读取PIR设备过滤door_status
    case readFilterByPirDelayResponseStatus // 读取PIR设备过滤delay_response_status
    case readFilterByPirMajorRange // 读取PIR设备Major过滤范围
    case readFilterByPirMinorRange // 读取PIR设备Minor过滤范围
    case readFilterByOtherStatus // 读取Other过滤条件开关
    case readFilterByOtherRelationship // 读取Other过滤条件的逻辑关系
    case readFilterByOtherConditions // 读取Other的过滤条件列表

    // MARK: - 定位参数读取
    case readWifiDataType // 读取WIFI定位数据格式
    case readWifiFixMechanism // 读取WIFI定位机制
    case readWifiPositioningTimeout // 读取WIFI扫描超时时间
    case readWifiNumberOfBSSID // 读取WIFI定位成功BSSID数量
    case readBluetoothFixMechanism // 读取蓝牙定位机制选择
    case readBlePositioningTimeout // 读取蓝牙定位超时时间
    case readBlePositioningNumberOfMac // 读取蓝牙定位成功MAC数量
    case readGPSPositioning // 读取GPS选择
    case readLCGpsExtrmeModeStatus // 读取GPS极限上传模式
    case readLCPositioningTimeout // 读取GPS定位超时时间(L76C)
    case readLCPDOP // 读取GPS PDOP配置(L76C)
    case readLRGPSDataType // 读取GPS定位数据格式(LR1110)
    case readLRPositioningTimeout // 读取GPS定位超时时间(LR1110)
    case readLRStatelliteThreshold // 读取GPS搜星数量(LR1110)
    case readLRPositioningSystem // 读取定位系统(LR1110)
    case readLRAutonomousAiding // 读取定位方式选择(LR1110)
    case readLRLatitudeLongitude // 读取辅助定位经纬度(LR1110)
    case readLRNotifyOnEphemerisStatus // 读取星历开始更新事件开关(LR1110)
    case readOfflineFixStatus // 读取离线定位功能开关状态

    // MARK: - 设备控制参数配置
    case powerOff // 关机
    case restartDevice // 配置设备重新入网
    case factoryReset // 设备恢复出厂设置
    case configDeviceTime // 配置时间戳
    case configTimeZone // 配置时区
    case configWorkMode // 配置工作模式
    case configShutdownPayloadStatus // 配置关机信息上报状态
    case configOFFByButton // 配置按键关机开关状态
    case configLowPowerPayloadStatus // 配置低电触发心跳开关状态
    case configLowPowerPrompt // 配置低电百分比
    case configHeartbeatInterval // 配置设备心跳间隔
    case configThreeAxisWakeupConditions // 配置三轴唤醒条件
    case configThreeAxisMotionParameters // 配置运动检测判断
    case configBuzzerSoundType // 配置蜂鸣器声效选择
    case configVibrationIntensity // 配置马达震动强度
    case resetMotorState // 清除马达异常状态
    case configIndicatorSettings // 配置指示灯开关状态
    case batteryReset // 清除电池电量数据
    case configAutoPowerOn // 配置充电自动开机开关

    // MARK: - 蓝牙参数配置
    case configNeedPassword // 配置是否需要连接密码
    case configPassword // 配置连接密码
    case configBroadcastTimeout // 配置蓝牙广播超时时间
    case configTxPower // 配置蓝牙TX Power
    case configDeviceName // 配置蓝牙广播名称
    case configAdvInterval // 配置蓝牙广播间隔

    // MARK: - 配置模式相关参数
    case configStandbyModePositioningStrategy // 配置待机模式定位策略
    case configPeriodicModePositioningStrategy // 配置定期模式定位策略
    case configPeriodicModeReportInterval // 配置定期模式上报间隔
    case configTimingModePositioningStrategy // 配置定时模式定位策略
    case configTimingModeReportingTimePoint // 配置定时模式时间点
    case configMotionModeEvents // 配置运动模式事件
    case configMotionModeNumberOfFixOnStart // 配置运动开始定位上报次数
    case configMotionModePosStrategyOnStart // 配置运动开始定位策略
    case configMotionModeReportIntervalInTrip // 配置运动中定位间隔
    case configMotionModePosStrategyInTrip // 配置运动中定位策略
    case configMotionModeTripEndTimeout // 配置运动结束判断时间
    case configMotionModeNumberOfFixOnEnd // 配置运动结束定位次数
    case configMotionModeReportIntervalOnEnd // 配置运动结束定位间隔
    case configMotionModePosStrategyOnEnd // 配置运动结束定位策略
    case configMotionModePosStrategyOnStationary // 配置静止状态下的定位策略
    case configMotionModeReportIntervalOnStationary // 配置静止状态下的定位间隔
    case configDownlinkForPositioningStrategy // 配置下行请求定位策略

    // MARK: - 蓝牙扫描过滤参数配置
    case configScanningPHYType // 配置蓝牙扫描PHY选择
    case configRssiFilterValue // 配置rssi过滤规则
    case configFilterRelationship // 配置广播内容过滤逻辑
    case configFilterByMacPreciseMatch // 配置精准过滤MAC开关
    case configFilterByMacReverseFilter // 配置反向过滤MAC开关
    case configFilterMACAddressList // 配置MAC过滤规则
    case configFilterByAdvNamePreciseMatch // 配置精准过滤Adv Name开关
    case configFilterByAdvNameReverseFilter // 配置反向过滤Adv Name开关
    case configFilterAdvNameList // 配置Adv Name过滤规则
    case configFilterByBeaconStatus // 配置iBeacon类型过滤开关
    case configFilterByBeaconMajor // 配置iBeacon类型过滤的Major范围
    case configFilterByBeaconMinor // 配置iBeacon类型过滤的Minor范围
    case configFilterByBeaconUUID // 配置iBeacon类型过滤的UUID
    case configFilterByUIDStatus // 配置UID类型过滤的开关状态
    case configFilterByUIDNamespaceID // 配置UID类型过滤的Namespace ID
    case configFilterByUIDInstanceID // 配置UID类型过滤的Instance ID
    case configFilterByURLStatus // 配置URL类型过滤的开关状态
    case configFilterByURLContent // 配置URL类型过滤的内容
    case configFilterByTLMStatus // 配置TLM过滤开关
    case configFilterByTLMVersion // 配置TLM过滤数据类型
    case configFilterByBXPBeaconStatus // 配置BXP-iBeacon类型过滤开关
    case configFilterByBXPBeaconMajor // 配置BXP-iBeacon类型过滤的Major范围
    case configFilterByBXPBeaconMinor // 配置BXP-iBeacon类型过滤的Minor范围
    case configFilterByBXPBeaconUUID // 配置BXP-iBeacon类型过滤的UUID
    case configFilterByBXPDeviceInfoStatus // 配置BXP-DeviceInfo过滤开关
    case configBXPAccFilterStatus // 配置BeaconX Pro-ACC设备过滤开关
    case configBXPTHFilterStatus // 配置BeaconX Pro-TH设备过滤开关
    case configFilterByBXPButtonStatus // 配置BXP-Button过滤开关
    case configFilterByBXPButtonAlarmStatus // 配置BXP-Button类型过滤内容
    case configFilterByBXPTagIDStatus // 配置BXP-TagID类型过滤开关
    case configPreciseMatchTagIDStatus // 配置BXP-TagID类型精准过滤Tag-ID开关
    case configReverseFilterTagIDStatus // 配置BXP-TagID类型反向过滤Tag-ID开关
    case configFilterBXPTagIDList // 配置BXP-TagID过滤规则
    case configFilterByPirStatus // 配置PIR设备过滤开关
    case configFilterByPirDetectionStatus // 配置PIR设备过滤sensor_detection_status
    case configFilterByPirSensorSensitivity // 配置PIR设备过滤sensor_sensitivity
    case configFilterByPirDoorStatus // 配置PIR设备过滤door_status
    case configFilterByPirDelayResponseStatus // 配置PIR设备过滤delay_response_status
    case configFilterByPirMajor // 配置PIR设备Major过滤范围
    case configFilterByPirMinor // 配置PIR设备Minor过滤范围
    case configFilterByOtherStatus // 配置Other过滤关系开关
    case configFilterByOtherRelationship // 配置Other过滤条件逻辑关系
    case configFilterByOtherConditions // 配置Other过滤条件列表

    // MARK: - 定位参数配置
    case configLCGpsExtrmeModeStatus // 配置GPS极限上传模式(L76C)
    case configLCPositioningTimeout // 配置GPS定位超时时间(L76C)
    case configLCPDOP // 配置PDOP(L76C)
    case configLRGPSDataType // 配置GPS定位数据格式(LR1110)
    case configLRPositioningTimeout // 配置GPS定位超时时间(LR1110)
    case configLRStatelliteThreshold // 配置GPS搜星数量(LR1110)
    case configLRPositioningSystem // 配置GPS定位星座(LR1110)
    case configLRAutonomousAiding // 配置定位方式选择(LR1110)
    case configLRLatitudeLongitude // 配置辅助定位经纬度(LR1110)
    case configLRNotifyOnEphemerisStatus // 配置星历开始更新事件开关(LR1110)
    case configWifiDataType // 配置WIFI定位数据格式
    case configWifiFixMechanism // 配置wifi定位机制
    case configWifiPositioningTimeout // 配置WIFI扫描超时时间
    case configWifiNumberOfBSSID // 配置WIFI定位成功BSSID数量
    case configBluetoothFixMechanism // 配置蓝牙定位机制
    case configBlePositioningTimeout // 配置蓝牙定位超时时间
    case configBlePositioningNumberOfMac // 配置蓝牙定位mac数量
    case configGPSPositioning // 配置GPS选择
    case configOfflineFix // 配置离线定位功能开关状态

    // MARK: - 密码特征
    case connectPassword // 连接设备时候发送密码

    // MARK: - 设备LoRa参数读取
    case readLorawanNetworkStatus // 读取LoRaWAN网络状态
    case readLorawanRegion // 读取LoRaWAN频段
    case readLorawanModem // 读取LoRaWAN入网类型
    case readLorawanDEVEUI // 读取LoRaWAN DEVEUI
    case readLorawanAPPEUI // 读取LoRaWAN APPEUI
    case readLorawanAPPKEY // 读取LoRaWAN APPKEY
    case readLorawanDEVADDR // 读取LoRaWAN DEVADDR
    case readLorawanAPPSKEY // 读取LoRaWAN APPSKEY
    case readLorawanNWKSKEY // 读取LoRaWAN NWKSKEY
    case readLorawanCH // 读取LoRaWAN CH
    case readLorawanDR // 读取LoRaWAN DR
    case readLorawanUplinkStrategy // 读取LoRaWAN数据发送策略
    case readLorawanDutyCycleStatus // 读取dutycyle
    case readLorawanADRACKLimit // 读取ADR_ACK_LIMIT
    case readLorawanADRACKDelay // 读取ADR_ACK_DELAY
    case readLorawanDevTimeSyncInterval // 读取同步时间同步间隔
    case readLorawanNetworkCheckInterval // 读取网络确认间隔
    case readDeviceInfoPayloadData // 读取设备信息包上行配置
    case readHeartbeatPayloadData // 读取心跳数据包上行配置
    case readLowPowerPayloadData // 读取低电状态数据包上行配置
    case readEventPayloadData // 读取事件信息包上行配置
    case readGPSLimitPayloadData // 读取GPS极限定位数据包上行配置
    case readPositioningPayloadData // 读取定位数据包上行配置

    // MARK: - 辅助功能读取
    case readDownlinkPositioningStrategy // 读取下行请求定位策略
    case readManDownDetection // 读取闲置功能使能
    case readManDownPositioningStrategy // 读取ManDown定位策略
    case readManDownDetectionTimeout // 读取ManDown检测超时时间
    case readManDownReportInterval // 读取ManDown定位数据上报间隔
    case readAlarmType // 读取报警类型选择
    case readExitAlarmTypeTime // 读取退出报警按键时长
    case readAlertAlarmTriggerMode // 读取Alert报警触发按键模式
    case readAlertAlarmPositioningStrategy // 读取Alert报警定位策略
    case readAlertAlarmNotifyStatus // 读取Alert报警事件通知
    case readSosAlarmTriggerMode // 读取SOS报警触发按键模式
    case readSosAlarmPositioningStrategy // 读取SOS报警定位策略
    case readSosAlarmReportInterval // 读取SOS报警数据上报间隔
    case readSosAlarmNotifyStatus // 读取SOS报警事件通知

    // MARK: - 室外定位参数
    case readOutdoorBLEReportInterval // 读取室外蓝牙定位上报间隔
    case readOutdoorGPSReportInterval // 读取室外GPS定位上报间隔

    // MARK: - 设备LoRa参数配置
    case configRegion // 配置LoRaWAN的region
    case configModem // 配置LoRaWAN的入网类型
    case configDEVEUI // 配置LoRaWAN的devEUI
    case configAPPEUI // 配置LoRaWAN的appEUI
    case configAPPKEY // 配置LoRaWAN的appKey
    case configDEVADDR // 配置LoRaWAN的DevAddr
    case configAPPSKEY // 配置LoRaWAN的APPSKEY
    case configNWKSKEY // 配置LoRaWAN的NwkSKey
    case configCHValue // 配置LoRaWAN的CH值
    case configDRValue // 配置LoRaWAN的DR值
    case configUplinkStrategy // 配置LoRaWAN数据发送策略
    case configDutyCycleStatus // 配置LoRaWAN的duty cycle
    case configLorawanADRACKLimit // 配置ADR_ACK_LIMIT
    case configLorawanADRACKDelay // 配置ADR_ACK_DELAY
    case configTimeSyncInterval // 配置LoRaWAN的同步指令间隔
    case configNetworkCheckInterval // 配置LoRaWAN的LinkCheckReq间隔
    case configDeviceInfoPayload // 配置设备信息包上行参数
    case configHeartbeatPayload // 配置心跳数据包上行参数
    case configLowPowerPayload // 配置低电状态数据包上行参数
    case configEventPayload // 配置事件信息包上行参数
    case configGPSLimitPayload // 配置GPS极限定位数据包上行参数
    case configPositioningPayload // 配置定位数据包上行参数

    // MARK: - 辅助功能配置
    case configDownlinkPositioningStrategy // 配置下行请求定位策略
    case configManDownDetectionStatus // 配置闲置功能使能
    case configManDownPositioningStrategy // 配置ManDown定位策略
    case configManDownDetectionTimeout // 配置ManDown检测超时时间
    case configManDownReportInterval // 配置ManDown定位数据上报间隔
    case configAlarmType // 配置报警类型选择
    case configExitAlarmTypeTime // 配置退出报警按键
    case configAlertAlarmTriggerMode // 配置Alert报警触发按键模式
    case configAlertAlarmPositioningStrategy // 配置Alert报警定位策略
    case configAlertAlarmNotifyEvent // 配置Alert报警事件通知
    case configSosAlarmTriggerMode // 配置SOS报警触发按键模式
    case configSosAlarmPositioningStrategy // 配置SOS报警定位策略
    case configSosAlarmReportInterval // 配置SOS报警定位数据上报间隔
    case configSosAlarmNotifyEvent // 配置SOS报警事件通知

    // MARK: - 存储数据协议
    case readNumberOfDaysStoredData // 读取多少天本地存储的数据
    case clearAllDatas // 清除存储的所有数据
    case pauseSendLocalData // 暂停/恢复数据传输
    case configOutdoorBLEReportInterval // 配置室外蓝牙定位上报间隔
    case configOutdoorGPSReportInterval // 配置室外GPS定位上报间隔

    // MARK: - V2协议(CMD占2字节) 连接密码
    case v2ConnectPassword // V2连接密码验证

    // MARK: - V2协议 设备信息
    case v2ReadFirmware // 读取产品固件版本
    case v2ReadHardware // 读取产品硬件版本
    case v2ReadSoftware // 读取产品需求版本
    case v2ReadDeviceModel // 读取产品型号
    case v2ReadManufacturer // 读取厂商信息
    case v2ReadMacAddress // 读取芯片MAC
    case v2ReadLR1110Version // 读取LR1110版本信息
    case v2ReadGPSModel // 读取硬件GPS型号
    case v2ReadMotorStatus // 读取马达异常状态
    case v2ClearMotorStatus // 清除马达异常状态
    case v2ReadBatteryVoltage // 读取电池电压
    case v2ReadFactoryTestStatus // 读取产测状态
    case v2ReadSelftestStatus // 读取自检状态

    // MARK: - V2协议 系统参数
    case v2ReadDeviceTime // 读取系统时间
    case v2ConfigDeviceTime // 配置系统时间
    case v2ReadTimeZone // 读取时区
    case v2ConfigTimeZone // 配置时区
    case v2ReadHeartbeatInterval // 读取设备心跳间隔
    case v2ConfigHeartbeatInterval // 配置设备心跳间隔
    case v2ReadIndicatorSettings // 读取指示灯开关
    case v2ConfigIndicatorSettings // 配置指示灯开关
    case v2ReadOffByButton // 读取按键关机开关
    case v2ConfigOffByButton // 配置按键关机开关
    case v2ReadShutdownPayloadStatus // 读取关机信息包开关
    case v2ConfigShutdownPayloadStatus // 配置关机信息包开关
    case v2ReadThreeAxisWakeupConditions // 读取三轴唤醒条件
    case v2ConfigThreeAxisWakeupConditions // 配置三轴唤醒条件
    case v2ReadThreeAxisMotionParameters // 读取运动检测判断
    case v2ConfigThreeAxisMotionParameters // 配置运动检测判断

    // MARK: - V2协议 设备控制
    case v2PowerOff // 设备关机
    case v2RestartDevice // 重启设备
    case v2FactoryReset // 恢复默认参数

    // MARK: - V2协议 电池管理
    case v2BatteryReset // 清除电池电量数据
    case v2ReadLowPowerPrompt // 读取低电百分比
    case v2ConfigLowPowerPrompt // 配置低电百分比
    case v2ReadLowPowerPayloadStatus // 读取低电信息包开关
    case v2ConfigLowPowerPayloadStatus // 配置低电信息包开关
    case v2ReadAutoPowerOn // 读取充电自动开机开关
    case v2ConfigAutoPowerOn // 配置充电自动开机开关

    // MARK: - V2协议 蓝牙广播参数
    case v2ReadConnectationNeedPassword // 读取蓝牙登陆密码开关
    case v2ConfigNeedPassword // 配置蓝牙登陆密码开关
    case v2ReadPassword // 读取蓝牙连接密码
    case v2ConfigPassword // 配置蓝牙连接密码
    case v2ReadBroadcastTimeout // 读取蓝牙广播超时时间
    case v2ConfigBroadcastTimeout // 配置蓝牙广播超时时间
    case v2ReadBeaconMode // 读取Beacon模式开关
    case v2ConfigBeaconMode // 配置Beacon模式开关
    case v2ReadAdvInterval // 读取广播间隔
    case v2ConfigAdvInterval // 配置广播间隔
    case v2ReadTxPower // 读取蓝牙TX Power
    case v2ConfigTxPower // 配置蓝牙TX Power
    case v2ReadDeviceName // 读取广播名称
    case v2ConfigDeviceName // 配置广播名称

    // MARK: - V2协议 工作模式
    case v2ReadWorkMode // 读取工作模式
    case v2ConfigWorkMode // 配置工作模式
    case v2ReadStandbyModePosStrategy // 读取待机模式定位策略
    case v2ConfigStandbyModePosStrategy // 配置待机模式定位策略
    case v2ReadPeriodicModePosStrategy // 读取定期模式定位策略
    case v2ConfigPeriodicModePosStrategy // 配置定期模式定位策略
    case v2ReadPeriodicModeReportInterval // 读取定期模式上报间隔
    case v2ConfigPeriodicModeReportInterval // 配置定期模式上报间隔
    case v2ReadTimingModePosStrategy // 读取定时模式定位策略
    case v2ConfigTimingModePosStrategy // 配置定时模式定位策略
    case v2ReadTimingModeTimePoint // 读取定时模式时间点
    case v2ConfigTimingModeTimePoint // 配置定时模式时间点
    case v2ReadMotionModeStartEvent // 读取运动开始事件信息开关
    case v2ConfigMotionModeStartEvent // 配置运动开始事件信息开关
    case v2ReadMotionModeFixOnStart // 读取运动开始定位开关
    case v2ConfigMotionModeFixOnStart // 配置运动开始定位开关
    case v2ReadMotionModePosStrategyOnStart // 读取运动开始定位策略
    case v2ConfigMotionModePosStrategyOnStart // 配置运动开始定位策略
    case v2ReadMotionModeNumberOfFixOnStart // 读取运动开始定位次数
    case v2ConfigMotionModeNumberOfFixOnStart // 配置运动开始定位次数
    case v2ReadMotionModeTripEvent // 读取运动中事件信息开关
    case v2ConfigMotionModeTripEvent // 配置运动中事件信息开关
    case v2ReadMotionModeFixInTrip // 读取运动中定位开关
    case v2ConfigMotionModeFixInTrip // 配置运动中定位开关
    case v2ReadMotionModePosStrategyInTrip // 读取运动中定位策略
    case v2ConfigMotionModePosStrategyInTrip // 配置运动中定位策略
    case v2ReadMotionModeReportIntervalInTrip // 读取运动中定位间隔
    case v2ConfigMotionModeReportIntervalInTrip // 配置运动中定位间隔
    case v2ReadMotionModeEndEvent // 读取运动结束事件信息开关
    case v2ConfigMotionModeEndEvent // 配置运动结束事件信息开关
    case v2ReadMotionModeFixOnEnd // 读取运动结束定位开关
    case v2ConfigMotionModeFixOnEnd // 配置运动结束定位开关
    case v2ReadMotionModePosStrategyOnEnd // 读取运动结束定位策略
    case v2ConfigMotionModePosStrategyOnEnd // 配置运动结束定位策略
    case v2ReadMotionModeReportIntervalOnEnd // 读取运动结束定位间隔
    case v2ConfigMotionModeReportIntervalOnEnd // 配置运动结束定位间隔
    case v2ReadMotionModeNumberOfFixOnEnd // 读取运动结束定位次数
    case v2ConfigMotionModeNumberOfFixOnEnd // 配置运动结束定位次数
    case v2ReadMotionModeTripEndTimeout // 读取运动结束判断时间
    case v2ConfigMotionModeTripEndTimeout // 配置运动结束判断时间
    case v2ReadMotionModeFixOnStationary // 读取静止定位开关
    case v2ConfigMotionModeFixOnStationary // 配置静止定位开关
    case v2ReadMotionModePosStrategyOnStationary // 读取静止状态定位策略
    case v2ConfigMotionModePosStrategyOnStationary // 配置静止状态定位策略
    case v2ReadMotionModeReportIntervalOnStationary // 读取静止状态上报间隔
    case v2ConfigMotionModeReportIntervalOnStationary // 配置静止状态上报间隔

    // 辅助功能参数
    case v2ReadDownlinkPosStrategy // 读取下行请求定位策略
    case v2ConfigDownlinkPosStrategy // 配置下行请求定位策略
    case v2ReadAlarmType // 读取报警类型选择
    case v2ConfigAlarmType // 配置报警类型选择
    case v2ReadManDownStatus // 读取ManDown功能开关
    case v2ConfigManDownStatus // 配置ManDown功能开关
    case v2ReadManDownTimeout // 读取ManDown检测超时时间
    case v2ConfigManDownTimeout // 配置ManDown检测超时时间
    case v2ReadManDownPosStrategy // 读取ManDown定位策略
    case v2ConfigManDownPosStrategy // 配置ManDown定位策略
    case v2ReadManDownReportInterval // 读取ManDown定位上报间隔
    case v2ConfigManDownReportInterval // 配置ManDown定位上报间隔
    case v2ReadManDownStartEvent // 读取ManDown开始事件开关
    case v2ConfigManDownStartEvent // 配置ManDown开始事件开关
    case v2ReadManDownEndEvent // 读取ManDown结束事件开关
    case v2ConfigManDownEndEvent // 配置ManDown结束事件开关
    case v2ReadAlertTriggerMode // 读取Alert报警触发按键
    case v2ConfigAlertTriggerMode // 配置Alert报警触发按键
    case v2ReadAlertExitTime // 读取Alert退出报警按键时长
    case v2ConfigAlertExitTime // 配置Alert退出报警按键时长
    case v2ReadAlertPosStrategy // 读取Alert报警定位策略
    case v2ConfigAlertPosStrategy // 配置Alert报警定位策略
    case v2ReadAlertStartEvent // 读取Alert报警开始事件通知
    case v2ConfigAlertStartEvent // 配置Alert报警开始事件通知
    case v2ReadAlertEndEvent // 读取Alert报警结束事件通知
    case v2ConfigAlertEndEvent // 配置Alert报警结束事件通知
    case v2ReadSosTriggerMode // 读取SOS报警触发按键
    case v2ConfigSosTriggerMode // 配置SOS报警触发按键
    case v2ReadSosExitTime // 读取SOS按键退出时长
    case v2ConfigSosExitTime // 配置SOS按键退出时长
    case v2ReadSosPosStrategy // 读取SOS报警定位策略
    case v2ConfigSosPosStrategy // 配置SOS报警定位策略
    case v2ReadSosReportInterval // 读取SOS持续定位上报间隔
    case v2ConfigSosReportInterval // 配置SOS持续定位上报间隔
    case v2ReadSosStartEvent // 读取SOS报警开始事件通知
    case v2ConfigSosStartEvent // 配置SOS报警开始事件通知
    case v2ReadSosEndEvent // 读取SOS报警结束事件通知
    case v2ConfigSosEndEvent // 配置SOS报警结束事件通知

    // MARK: - V2协议 定位参数
    case v2ReadOfflineFixStatus // 读取离线定位开关
    case v2ConfigOfflineFixStatus // 配置离线定位开关
    case v2ReadLCGpsExtrmeModeStatus // 读取GPS极限上传开关(L76K)
    case v2ConfigLCGpsExtrmeModeStatus // 配置GPS极限上传开关(L76K)
    case v2ReadOutdoorBLEReportInterval // 读取室外蓝牙定位上报间隔
    case v2ConfigOutdoorBLEReportInterval // 配置室外蓝牙定位上报间隔
    case v2ReadOutdoorGPSReportInterval // 读取室外GPS定位上报间隔
    case v2ConfigOutdoorGPSReportInterval // 配置室外GPS定位上报间隔
    case v2ReadWifiFixMechanism // 读取WIFI定位机制
    case v2ConfigWifiFixMechanism // 配置WIFI定位机制
    case v2ReadWifiPositioningTimeout // 读取WIFI扫描超时时间
    case v2ConfigWifiPositioningTimeout // 配置WIFI扫描超时时间
    case v2ReadWifiNumberOfBSSID // 读取WIFI定位成功BSSID数量
    case v2ConfigWifiNumberOfBSSID // 配置WIFI定位成功BSSID数量
    case v2ReadWifiDataType // 读取WIFI定位数据格式
    case v2ConfigWifiDataType // 配置WIFI定位数据格式
    case v2ReadScanningPHYType // 读取蓝牙扫描PHY过滤规则
    case v2ConfigScanningPHYType // 配置蓝牙扫描PHY过滤规则
    case v2ReadRssiFilterValue // 读取RSSI过滤规则
    case v2ConfigRssiFilterValue // 配置RSSI过滤规则
    case v2ReadFilterRelationship // 读取广播内容过滤逻辑
    case v2ConfigFilterRelationship // 配置广播内容过滤逻辑
    case v2ReadBluetoothFixMechanism // 读取蓝牙定位机制
    case v2ConfigBluetoothFixMechanism // 配置蓝牙定位机制
    case v2ReadBlePositioningTimeout // 读取蓝牙定位超时时间
    case v2ConfigBlePositioningTimeout // 配置蓝牙定位超时时间
    case v2ReadBlePositioningNumberOfMac // 读取蓝牙定位成功MAC数量
    case v2ConfigBlePositioningNumberOfMac // 配置蓝牙定位成功MAC数量
    case v2ReadLCPDOP // 读取GPS_L76K定位PDOP
    case v2ConfigLCPDOP // 配置GPS_L76K定位PDOP
    case v2ReadLCPositioningTimeout // 读取GPS_L76K粗定位超时时长
    case v2ConfigLCPositioningTimeout // 配置GPS_L76K粗定位超时时长
    case v2ReadLRGPSDataType // 读取GPS_LR1110定位数据格式
    case v2ConfigLRGPSDataType // 配置GPS_LR1110定位数据格式
    case v2ReadLRPositioningTimeout // 读取GPS_LR1110定位超时时间
    case v2ConfigLRPositioningTimeout // 配置GPS_LR1110定位超时时间
    case v2ReadLRStatelliteThreshold // 读取GPS_LR1110定位搜星数量
    case v2ConfigLRStatelliteThreshold // 配置GPS_LR1110定位搜星数量
    case v2ReadLRPositioningSystem // 读取GPS_LR1110定位星座
    case v2ConfigLRPositioningSystem // 配置GPS_LR1110定位星座
    case v2ReadLRAutonomousAiding // 读取GPS_LR1110定位方式选择
    case v2ConfigLRAutonomousAiding // 配置GPS_LR1110定位方式选择
    case v2ReadLRLatitudeLongitude // 读取GPS_LR1110辅助定位经纬度
    case v2ConfigLRLatitudeLongitude // 配置GPS_LR1110辅助定位经纬度
    case v2ReadLRNotifyOnEphemerisStatus // 读取星历更新事件开关
    case v2ConfigLRNotifyOnEphemerisStatus // 配置星历更新事件开关

    // MARK: - V2协议 定时+定期模式
    case v2ReadTimeSegmentedModePosStrategy // 读取定时+定期模式定位策略
    case v2ConfigTimeSegmentedModePosStrategy // 配置定时+定期模式定位策略
    case v2ReadTimeSegmentedModeTimePeriod // 读取定时+定期模式时间段
    case v2ConfigTimeSegmentedModeTimePeriod // 配置定时+定期模式时间段

    // MARK: - V2协议 LoRa网络参数
    case v2ReadLorawanNetworkStatus // 读取LoRaWAN网络状态
    case v2ReadLorawanRegion // 读取LoRaWAN频段
    case v2ConfigLorawanRegion // 配置LoRaWAN频段
    case v2ReadLorawanModem // 读取LoRaWAN入网类型
    case v2ConfigLorawanModem // 配置LoRaWAN入网类型
    case v2ReadLorawanDEVEUI // 读取DEVEUI
    case v2ConfigLorawanDEVEUI // 配置DEVEUI
    case v2ReadLorawanAPPEUI // 读取APPEUI
    case v2ConfigLorawanAPPEUI // 配置APPEUI
    case v2ReadLorawanAPPKEY // 读取APPKEY
    case v2ConfigLorawanAPPKEY // 配置APPKEY
    case v2ReadLorawanDEVADDR // 读取DEVADDR
    case v2ConfigLorawanDEVADDR // 配置DEVADDR
    case v2ReadLorawanAPPSKEY // 读取APPSKEY
    case v2ConfigLorawanAPPSKEY // 配置APPSKEY
    case v2ReadLorawanNWKSKEY // 读取NWKSKEY
    case v2ConfigLorawanNWKSKEY // 配置NWKSKEY
    case v2ReadLorawanADRACKLimit // 读取ADR_ACK_LIMIT
    case v2ConfigLorawanADRACKLimit // 配置ADR_ACK_LIMIT
    case v2ReadLorawanADRACKDelay // 读取ADR_ACK_DELAY
    case v2ConfigLorawanADRACKDelay // 配置ADR_ACK_DELAY
    case v2ReadLorawanDevNonce // 读取DevNonce
    case v2ConfigLorawanDevNonce // 配置DevNonce
    case v2ReadLorawanCH // 读取CH
    case v2ConfigLorawanCH // 配置CH
    case v2ReadLorawanJoinDR // 读取入网DR
    case v2ConfigLorawanJoinDR // 配置入网DR
    case v2ReadLorawanUplinkStrategy // 读取数据发送策略
    case v2ConfigLorawanUplinkStrategy // 配置数据发送策略
    case v2ReadLorawanDutyCycle // 读取dutycycle
    case v2ConfigLorawanDutyCycle // 配置dutycycle
    case v2ReadLorawanTimeSyncInterval // 读取devtime间隔
    case v2ConfigLorawanTimeSyncInterval // 配置devtime间隔
    case v2ReadLorawanNetworkCheckInterval // 读取linkcheck间隔
    case v2ConfigLorawanNetworkCheckInterval // 配置linkcheck间隔

    // MARK: - V2协议 LoRa上行配置
    case v2ReadDeviceInfoPayloadConfig // 读取设备信息包上行配置
    case v2ConfigDeviceInfoPayloadConfig // 配置设备信息包上行配置
    case v2ReadHeartbeatPayloadConfig // 读取心跳包上行配置
    case v2ConfigHeartbeatPayloadConfig // 配置心跳包上行配置
    case v2ReadLowPowerPayloadConfig // 读取低电包上行配置
    case v2ConfigLowPowerPayloadConfig // 配置低电包上行配置
    case v2ReadShutdownPayloadConfig // 读取关机信息包上行配置
    case v2ConfigShutdownPayloadConfig // 配置关机信息包上行配置
    case v2ReadEventPayloadConfig // 读取事件信息包上行配置
    case v2ConfigEventPayloadConfig // 配置事件信息包上行配置
    case v2ReadPositioningPayloadConfig // 读取定位信息包上行配置
    case v2ConfigPositioningPayloadConfig // 配置定位信息包上行配置
    case v2ReadBatteryPayloadConfig // 读取电池消耗包上行配置
    case v2ConfigBatteryPayloadConfig // 配置电池消耗包上行配置
    case v2ReadLocalStoragePayloadConfig // 读取本地存储包上行配置
    case v2ConfigLocalStoragePayloadConfig // 配置本地存储包上行配置
    case v2ReadGPSLimitPayloadConfig // 读取极限GPS定位包上行配置
    case v2ConfigGPSLimitPayloadConfig // 配置极限GPS定位包上行配置
    case v2ReadGatewayPayloadConfig // 读取蓝牙网关包上行配置
    case v2ConfigGatewayPayloadConfig // 配置蓝牙网关包上行配置
    case v2ReadProductConfigPayloadConfig // 读取产品配置包上行配置
    case v2ConfigProductConfigPayloadConfig // 配置产品配置包上行配置

    // MARK: - V2协议 蓝牙网关参数
    case v2ReadGatewayStrategy // 读取网关策略选择
    case v2ConfigGatewayStrategy // 配置网关策略选择
    case v2ReadGatewayDuplicateFilter // 读取网关重复数据过滤规则
    case v2ConfigGatewayDuplicateFilter // 配置网关重复数据过滤规则
    case v2ReadGatewayRetainStrategy // 读取扫描数据保留策略
    case v2ConfigGatewayRetainStrategy // 配置扫描数据保留策略
    case v2ReadGatewayMaxReportLength // 读取扫描数据最大上报长度
    case v2ConfigGatewayMaxReportLength // 配置扫描数据最大上报长度
    case v2ReadGatewayBXPSeparateReport // 读取BXP设备单独上报开关
    case v2ConfigGatewayBXPSeparateReport // 配置BXP设备单独上报开关
    case v2ReadGatewayTimingScanDuration // 读取定时扫描扫描时长
    case v2ConfigGatewayTimingScanDuration // 配置定时扫描扫描时长
    case v2ReadGatewayTimingScanTimePoint // 读取定时扫描时间点
    case v2ConfigGatewayTimingScanTimePoint // 配置定时扫描时间点
    case v2ReadGatewayPeriodicScanParams // 读取定期扫描扫描参数
    case v2ConfigGatewayPeriodicScanParams // 配置定期扫描扫描参数
    case v2ReadGatewayScanAlwaysReportInterval // 读取扫描常开定期上报间隔
    case v2ConfigGatewayScanAlwaysReportInterval // 配置扫描常开定期上报间隔
    case v2ReadGatewayPeriodicScanReportParams // 读取定期扫描定期上报扫描参数
    case v2ConfigGatewayPeriodicScanReportParams // 配置定期扫描定期上报扫描参数
    case v2ReadGatewayScanAlwaysReportTimePoint // 读取扫描常开定时上报时间点
    case v2ConfigGatewayScanAlwaysReportTimePoint // 配置扫描常开定时上报时间点
    case v2ReadGatewayTimingScanReportDuration // 读取定时扫描定时上报扫描时长
    case v2ConfigGatewayTimingScanReportDuration // 配置定时扫描定时上报扫描时长
    case v2ReadGatewayTimingScanReportScanPoint // 读取定时扫描定时上报扫描时间点
    case v2ConfigGatewayTimingScanReportScanPoint // 配置定时扫描定时上报扫描时间点
    case v2ReadGatewayTimingScanReportReportPoint // 读取定时扫描定时上报上报时间点
    case v2ConfigGatewayTimingScanReportReportPoint // 配置定时扫描定时上报上报时间点
    case v2ReadGatewayPeriodicScanReportScanParams // 读取定期扫描定时上报扫描参数
    case v2ConfigGatewayPeriodicScanReportScanParams // 配置定期扫描定时上报扫描参数
    case v2ReadGatewayPeriodicScanReportReportPoint // 读取定期扫描定时上报上报时间点
    case v2ConfigGatewayPeriodicScanReportReportPoint // 配置定期扫描定时上报上报时间点
    case v2ReadGatewayRssiFilter // 读取网关RSSI过滤规则
    case v2ConfigGatewayRssiFilter // 配置网关RSSI过滤规则
    case v2ReadGatewayFilterRelationship // 读取网关广播内容过滤逻辑
    case v2ConfigGatewayFilterRelationship // 配置网关广播内容过滤逻辑
    case v2ReadGatewayDeviceTypeFilter // 读取网关设备类型过滤开关
    case v2ConfigGatewayDeviceTypeFilter // 配置网关设备类型过滤开关

    // MARK: - V2协议 网关上报内容
    case v2ReadGatewayBeaconContent // 读取iBeacon上报内容
    case v2ConfigGatewayBeaconContent // 配置iBeacon上报内容
    case v2ReadGatewayUIDContent // 读取EddyStone-UID上报内容
    case v2ConfigGatewayUIDContent // 配置EddyStone-UID上报内容
    case v2ReadGatewayURLContent // 读取EddyStone-URL上报内容
    case v2ConfigGatewayURLContent // 配置EddyStone-URL上报内容
    case v2ReadGatewayTLMContent // 读取EddyStone-TLM上报内容
    case v2ConfigGatewayTLMContent // 配置EddyStone-TLM上报内容
    case v2ReadGatewayBXPAccContent // 读取BXP-ACC上报内容
    case v2ConfigGatewayBXPAccContent // 配置BXP-ACC上报内容
    case v2ReadGatewayBXPTHContent // 读取BXP-T&H上报内容
    case v2ConfigGatewayBXPTHContent // 配置BXP-T&H上报内容
    case v2ReadGatewayBXPInfoContent // 读取BXP-DeviceInfo上报内容
    case v2ConfigGatewayBXPInfoContent // 配置BXP-DeviceInfo上报内容
    case v2ReadGatewayBXPTagContent // 读取BXP-T&S上报内容
    case v2ConfigGatewayBXPTagContent // 配置BXP-T&S上报内容
    case v2ReadGatewayBXPTofContent // 读取BXP-TOF上报内容
    case v2ConfigGatewayBXPTofContent // 配置BXP-TOF上报内容
    case v2ReadGatewayBXPPirContent // 读取BXP-PIR上报内容
    case v2ConfigGatewayBXPPirContent // 配置BXP-PIR上报内容
    case v2ReadGatewayBXPBeaconContent // 读取BXP-iBeacon上报内容
    case v2ConfigGatewayBXPBeaconContent // 配置BXP-iBeacon上报内容
    case v2ReadGatewayBXPButtonContent // 读取BXP-Button上报内容
    case v2ConfigGatewayBXPButtonContent // 配置BXP-Button上报内容
    case v2ReadGatewayNanoBeaconContent // 读取NanoBeacon Info上报内容
    case v2ConfigGatewayNanoBeaconContent // 配置NanoBeacon Info上报内容
}
