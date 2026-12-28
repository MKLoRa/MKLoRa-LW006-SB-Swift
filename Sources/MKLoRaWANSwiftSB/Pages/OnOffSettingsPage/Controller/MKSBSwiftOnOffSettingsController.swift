//
//  MKSBSwiftOnOffSettingsController.swift
//  MKLoRaWANSwiftSB
//
//  ON/OFF Settings 页（对应 OC `MKSBOnOffSettingsController`）
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKSBSwiftOnOffSettingsController: MKSwiftBaseViewController, UITableViewDelegate {

    private lazy var dataModel: MKSBSwiftOnOffSettingsModel = {
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            return MKSBSwiftOnOffSettingsV2Model()
        }
        return MKSBSwiftOnOffSettingsModel()
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var dataList: [MKSwiftTextSwitchCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellModel = dataList[indexPath.row]
        return cellModel.cellHeightWithContentWidth(MKScreen.width)
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configShutDownPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            MKSBSwiftV2Interface.sb_v2_configShutdownPayloadStatus(isOn, sucBlock: { [weak self] in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                let cellModel = self.dataList[0]
                cellModel.isOn = isOn
                self.dataModel.payload = isOn
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(0, inSection: 0, with: .none)
            })
            return
        }
        MKSBSwiftInterface.sb_configShutdownPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.dataList[0]
            cellModel.isOn = isOn
            self.dataModel.payload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(0, inSection: 0, with: .none)
        })
    }

    private func configOffByButton(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            MKSBSwiftV2Interface.sb_v2_configOffByButtonStatus(isOn, sucBlock: { [weak self] in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                let cellModel = self.dataList[1]
                cellModel.isOn = isOn
                self.dataModel.button = isOn
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(1, inSection: 0, with: .none)
            })
            return
        }
        MKSBSwiftInterface.sb_configOFFByButton(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.dataList[1]
            cellModel.isOn = isOn
            self.dataModel.button = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(1, inSection: 0, with: .none)
        })
    }

    private func configAutoPowerOn(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            MKSBSwiftV2Interface.sb_v2_configAutoPowerOnStatus(isOn, sucBlock: { [weak self] in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                let cellModel = self.dataList[3]
                cellModel.isOn = isOn
                self.dataModel.powerOn = isOn
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(3, inSection: 0, with: .none)
            })
            return
        }
        MKSBSwiftInterface.sb_configAutoPowerOn(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.dataList[3]
            cellModel.isOn = isOn
            self.dataModel.powerOn = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(3, inSection: 0, with: .none)
        })
    }

    // MARK: - 开关机

    private func powerOff() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.tableView.mk_reloadRow(2, inSection: 0, with: .none)
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.commandPowerOff()
        })
        let msg = "Are you sure to turn off the device? Please make sure the device has a button to turn on!"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!",
                            message: msg,
                            notificationName: "mk_bv_needDismissAlert")
    }

    private func commandPowerOff() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            MKSBSwiftV2Interface.sb_v2_powerOff(sucBlock: {
                MKSwiftHudManager.shared.hide()
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(2, inSection: 0, with: .none)
            })
            return
        }
        MKSBSwiftInterface.sb_powerOff(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(2, inSection: 0, with: .none)
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        dataList.removeAll()

        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Shut-Down Payload"
        cellModel1.isOn = dataModel.payload
        dataList.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "OFF by Button"
        cellModel2.isOn = dataModel.button
        dataList.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Power Off"
        cellModel3.isOn = dataModel.powerOff
        dataList.append(cellModel3)

        let cellModel4 = MKSwiftTextSwitchCellModel()
        cellModel4.index = 3
        cellModel4.msg = "Auto Power On"
        cellModel4.isOn = dataModel.powerOn
        cellModel4.noteMsg = "*When the battery run out, the device will be turned on when the device is in charged."
        dataList.append(cellModel4)

        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "ON/OFF Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDataSource
extension MKSBSwiftOnOffSettingsController: UITableViewDataSource {

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKSBSwiftOnOffSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Shut-Down Payload
            configShutDownPayload(isOn)
            return
        }
        if index == 1 {
            // OFF by Button
            configOffByButton(isOn)
            return
        }
        if index == 2 {
            // Power Off
            powerOff()
            return
        }
        if index == 3 {
            // Auto Power On
            configAutoPowerOn(isOn)
            return
        }
    }
}
