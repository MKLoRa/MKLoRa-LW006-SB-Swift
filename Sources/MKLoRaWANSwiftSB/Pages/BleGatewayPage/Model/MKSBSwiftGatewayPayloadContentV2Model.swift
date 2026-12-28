//
//  MKSBSwiftGatewayPayloadContentV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关上报内容(Payload Contents)选择数据源
//  对应 OC `MKSBGatewayPayloadContentV2Model`
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayPayloadContentV2Model: NSObject, MKLoRaSwiftPayloadContentPageProtocol {

    public func beaconContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftBeaconContentController()
        controller.pageProtocol = MKSBSwiftGatewayBeaconContentV2Model()
        return controller
    }

    public func uidContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftUIDContentController()
        controller.pageProtocol = MKSBSwiftGatewayUIDContentV2Model()
        return controller
    }

    public func urlContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftURLContentController()
        controller.pageProtocol = MKSBSwiftGatewayURLContentV2Model()
        return controller
    }

    public func tlmContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftTLMContentController()
        controller.pageProtocol = MKSBSwiftGatewayTLMContentV2Model()
        return controller
    }

    public func bxpBeaconContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftBXPBeaconContentController()
        controller.pageProtocol = MKSBSwiftGatewayBXPBeaconContentV2Model()
        return controller
    }

    public func bxpInfoContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftBXPInfoContentController()
        controller.pageProtocol = MKSBSwiftGatewayBXPInfoContentV2Model()
        return controller
    }

    public func bxpAccContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftBXPAccContentController()
        controller.pageProtocol = MKSBSwiftGatewayBXPAccContentV2Model()
        return controller
    }

    public func bxpTHContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftBXPTHContentController()
        controller.pageProtocol = MKSBSwiftGatewayBXPTHContentV2Model()
        return controller
    }

    public func bxpButtonContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftBXPButtonContentController()
        controller.pageProtocol = MKSBSwiftGatewayBXPButtonContentV2Model()
        return controller
    }

    public func bxpTagContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftBXPTagContentController()
        controller.pageProtocol = MKSBSwiftGatewayBXPTagContentV2Model()
        return controller
    }

    public func tofContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftTofContentController()
        controller.pageProtocol = MKSBSwiftGatewayTofContentV2Model()
        return controller
    }

    public func pirContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftPirContentController()
        controller.pageProtocol = MKSBSwiftGatewayPirContentV2Model()
        return controller
    }

    public func nanoBeaconContentViewController() -> UIViewController? {
        let controller = MKLoRaSwiftNanoBeaconContentController()
        controller.pageProtocol = MKSBSwiftGatewayNanoBeaconContentV2Model()
        return controller
    }

    public func payloadContentPageShowNanoBeacon() -> Bool {
        true
    }
}
