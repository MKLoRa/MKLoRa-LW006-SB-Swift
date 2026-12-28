//
//  MKSBSwiftLRGpsFixModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation

import MKBaseSwiftModule

/// GPS Fix（LR1110）页数据模型（对应 OC `MKSBLRGpsFixModel`）
public class MKSBSwiftLRGpsFixModel: NSObject {

    /// 5 ~ 50
    public var timeout: String = ""

    /// 4 ~ 10
    public var threshold: String = ""

    /// 0:DAS(Semtech)  1:Customer
    public var dataType: Int = 0

    /// 0:GPS 1:Beidou 2:GPS&Beidou
    public var postionSystem: Int = 0

    public var aiding: Bool = false

    /// -9000000 ~ 9000000
    public var latitude: String = ""

    /// -18000000 ~ 18000000
    public var longitude: String = ""

    public var start: Bool = false

    public var end: Bool = false

    private let readQueue = DispatchQueue(label: "LRGpsFixQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read Positioning Timeout Error", block: failedBlock)
                return
            }

            if !self.readStatelliteThreshold() {
                self.operationFailedBlock(with: "Read Statellite Threshold Error", block: failedBlock)
                return
            }

            if !self.readGPSDataType() {
                self.operationFailedBlock(with: "Read GPS Data Type Error", block: failedBlock)
                return
            }

            if !self.readPositioningSystem() {
                self.operationFailedBlock(with: "Read Positioning System Error", block: failedBlock)
                return
            }

            if !self.readAiding() {
                self.operationFailedBlock(with: "Read Autonomous Aiding Error", block: failedBlock)
                return
            }

            if !self.readLatitudeLongitude() {
                self.operationFailedBlock(with: "Read Latitude Longitude Error", block: failedBlock)
                return
            }

            if !self.readEphemeris() {
                self.operationFailedBlock(with: "Read Notify On Ephemeris Error", block: failedBlock)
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

            if !self.configStatelliteThreshold() {
                self.operationFailedBlock(with: "Config Statellite Threshold Error", block: failedBlock)
                return
            }

            if !self.configGPSDataType() {
                self.operationFailedBlock(with: "Config GPS Data Type Error", block: failedBlock)
                return
            }

            if !self.configPositioningSystem() {
                self.operationFailedBlock(with: "Config Positioning System Error", block: failedBlock)
                return
            }

            if !self.configAiding() {
                self.operationFailedBlock(with: "Config Autonomous Aiding Error", block: failedBlock)
                return
            }

            if self.aiding {
                if !self.configLatitudeLongitude() {
                    self.operationFailedBlock(with: "Config Latitude Longitude Error", block: failedBlock)
                    return
                }

                if !self.configEphemeris() {
                    self.operationFailedBlock(with: "Config Notify On Ephemeris Error", block: failedBlock)
                    return
                }
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface（子类覆写）

    func readPositioningTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLRPositioningTimeout(sucBlock: { returnData in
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
        MKSBSwiftInterface.sb_configLRPositioningTimeout(MKSBSwiftValue.int(timeout), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readStatelliteThreshold() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLRStatelliteThreshold(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.threshold = MKSBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configStatelliteThreshold() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLRStatelliteThreshold(MKSBSwiftValue.int(threshold), sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readGPSDataType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLRGPSDataType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.dataType = MKSBSwiftValue.int(result?["dataType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configGPSDataType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLRGPSDataType(MKSBSwiftDataFormat(rawValue: dataType) ?? .das, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readPositioningSystem() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLRPositioningSystem(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.postionSystem = MKSBSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configPositioningSystem() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLRPositioningSystem(MKSBSwiftPositioningSystem(rawValue: postionSystem) ?? .gps, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readAiding() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLRAutonomousAiding(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.aiding = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configAiding() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLRAutonomousAiding(aiding, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readLatitudeLongitude() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLRLatitudeLongitude(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.longitude = MKSBSwiftValue.string(result?["longitude"])
            self.latitude = MKSBSwiftValue.string(result?["latitude"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configLatitudeLongitude() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLRLatitude(MKSBSwiftValue.int(latitude),
                                               longitude: MKSBSwiftValue.int(longitude),
                                               sucBlock: {
                                                   success = true
                                                   self.semaphore.signal()
                                               }, failedBlock: { _ in
                                                   self.semaphore.signal()
                                               })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readEphemeris() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLRNotifyOnEphemerisStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.start = MKSBSwiftValue.bool(result?["start"])
            self.end = MKSBSwiftValue.bool(result?["end"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configEphemeris() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configLRNotifyOnEphemerisStartStatus(start, endStatus: end, sucBlock: {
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
            let error = NSError(domain: "LRGpsFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        if !MKValid.isStringValid(timeout) || MKSBSwiftValue.int(timeout) < 5 || MKSBSwiftValue.int(timeout) > 50 {
            return false
        }
        if !MKValid.isStringValid(threshold) || MKSBSwiftValue.int(threshold) < 4 || MKSBSwiftValue.int(threshold) > 10 {
            return false
        }
        if aiding {
            if !MKValid.isStringValid(latitude)
                || MKSBSwiftValue.int(latitude) < -9000000
                || MKSBSwiftValue.int(latitude) > 9000000 {
                return false
            }
            if !MKValid.isStringValid(longitude)
                || MKSBSwiftValue.int(longitude) < -18000000
                || MKSBSwiftValue.int(longitude) > 18000000 {
                return false
            }
        }
        return true
    }
}
