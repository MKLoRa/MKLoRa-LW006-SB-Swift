//
//  MKSBSwiftPositionController.swift
//  MKLoRaWANSwiftSB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Positioning Strategy 页（对应 OC `MKSBPositionController`）
public class MKSBSwiftPositionController: MKSwiftBaseViewController {

    private lazy var dataModel: MKSBSwiftPositionPageModel = {
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            return MKSBSwiftPositionV2Model()
        }
        return MKSBSwiftPositionPageModel()
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDatasFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_sb_popToRootViewControllerNotification, object: nil)
    }

    // MARK: - interface

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()

            let cellModel = self.section1List[0]
            cellModel.isOn = self.dataModel.offline

            self.tableView.reloadData()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice(_ offline: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configOffline(offline, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")

            self.dataModel.offline = offline
            let cellModel = self.section1List[0]
            cellModel.isOn = offline
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadData()
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        for _ in 0 ..< 3 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "WIFI Fix"
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "Bluetooth Fix"
        section0List.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.showRightIcon = true
        cellModel3.leftMsg = "GPS Fix"
        section0List.append(cellModel3)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Offline Fix"
        cellModel.noteMsg = "* Whether to enable positioning when the device fails to connect to the Lorawan network"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "BLE&GPS"
        section2List.append(cellModel1)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Positioning Strategy"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKSBSwiftPositionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 {
            let cellModel = section1List[0]
            return cellModel.cellHeightWithContentWidth(UIScreen.main.bounds.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // WIFI Fix
            let vc = MKSBSwiftWifiFixController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 0 && indexPath.row == 1 {
            // Bluetooth Fix
            let vc = MKLoRaSwiftBleFixController()
            if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
                vc.pageProtocol = MKSBSwiftBleFixV2Model()
            } else {
                vc.pageProtocol = MKSBSwiftBleFixDataModel()
            }
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 0 && indexPath.row == 2 {
            // GPS Fix
            if MKSBSwiftConnectModel.shared.deviceType == "00" {
                // L76C
                let vc = MKLoRaSwiftLCGpsFixController()
                if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
                    vc.pageProtocol = MKSBSwiftLCGpsFixV2Model()
                } else {
                    vc.pageProtocol = MKSBSwiftLCGpsFixModel()
                }
                navigationController?.pushViewController(vc, animated: true)
                return
            }
            // LR1110
            let vc = MKSBSwiftLRGpsFixController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 2 && indexPath.row == 0 {
            // BLE&GPS
            let vc = MKLoRaSwiftOutdoorFixController()
            if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
                vc.pageProtocol = MKSBSwiftOutdoorFixV2Model()
            } else {
                vc.pageProtocol = MKSBSwiftOutdoorFixModel()
            }
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKSBSwiftPositionController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKSBSwiftPositionController: MKSwiftTextSwitchCellDelegate {

    /// 开关状态发生改变了
    /// - Parameters:
    ///   - isOn: 当前开关状态
    ///   - index: 当前 cell 所在的 index
    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Offline Fix
            saveDataToDevice(isOn)
            return
        }
    }
}
