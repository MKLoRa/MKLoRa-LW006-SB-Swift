//
//  MKSBSwiftSelftestController.swift
//  MKLoRaWANSwiftSB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// Selftest Interface 页（对应 OC `MKSBSelftestController`）
public class MKSBSwiftSelftestController: MKSwiftBaseViewController {

    private lazy var dataModel: MKSBSwiftSelftestModel = MKSBSwiftSelftestModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// Selftest Status
    private var section0List: [MKSBSwiftSelftestCellModel] = []

    /// PCBA Status
    private var section1List: [MKSBSwiftPCBAStatusCellModel] = []

    /// GPS Positioning
    private var section2List: [MKSwiftTextButtonCellModel] = []

    /// Battery information
    private var section3List: [MKSBSwiftBatteryInfoCellModel] = []

    /// Battery Reset
    private var section4List: [MKSwiftButtonMsgCellModel] = []

    /// Motor State
    private var section5List: [MKSwiftNormalTextCellModel] = []

    /// Reset Motor State
    private var section6List: [MKSwiftButtonMsgCellModel] = []

    /// HW Version
    private var section7List: [MKSwiftDeviceInfoCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let gpsPositioningList = ["Traditional GPS module", "LoRa Cloud"]

    deinit {
        print("MKSBSwiftSelftestController销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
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

    // MARK: - 清除电池数据

    private func batteryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {})

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendBatteryResetCommandToDevice()
        })

        let msg = "Are you sure to reset battery?"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!",
                            message: msg,
                            notificationName: Notification.Name.mk_sb_needDismissAlert.rawValue)
    }

    private func sendBatteryResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_batteryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.reloadBatteryDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func resetMotorState() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_resetMotorState(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.reloadMotoState()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configGPSPositioning(_ index: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_configGPSPositioning(MKSBSwiftGpsPositioningType(rawValue: index) ?? .traditionalGpsModule,
                                                   sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section2List[0]
            cellModel.dataListIndex = index
            self.dataModel.gpsPositioning = index
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func reloadBatteryDatas() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section3List[0]
            cellModel.workTimes = self.dataModel.workTimes
            cellModel.advCount = self.dataModel.advCount
            cellModel.flashOperationCount = self.dataModel.flashOperationCount
            cellModel.axisWakeupTimes = self.dataModel.axisWakeupTimes
            cellModel.blePostionTimes = self.dataModel.blePostionTimes
            cellModel.wifiPostionTimes = self.dataModel.wifiPostionTimes
            cellModel.gpsPostionTimes = self.dataModel.gpsPostionTimes
            cellModel.loraSendCount = self.dataModel.loraSendCount
            cellModel.loraPowerConsumption = self.dataModel.loraPowerConsumption

            self.tableView.mk_reloadSection(3, with: .none)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func reloadMotoState() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section5List[0]
            cellModel.rightMsg = (self.dataModel.motorState == 0 ? "Normal" : "Fault")

            self.tableView.mk_reloadSection(5, with: .none)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()

        for _ in 0 ..< 8 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSBSwiftSelftestCellModel()
        if MKSBSwiftValue.int(dataModel.l76c) == 0
            && MKSBSwiftValue.int(dataModel.acceData) == 0
            && MKSBSwiftValue.int(dataModel.flash) == 0 {
            cellModel.value0 = "0"
        }
        cellModel.value1 = (MKSBSwiftValue.int(dataModel.l76c) == 1 ? "1" : "")
        cellModel.value2 = (MKSBSwiftValue.int(dataModel.acceData) == 1 ? "2" : "")
        cellModel.value3 = (MKSBSwiftValue.int(dataModel.flash) == 1 ? "3" : "")

        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSBSwiftPCBAStatusCellModel()
        cellModel.value0 = (MKSBSwiftValue.int(dataModel.pcbaStatus) == 0 ? "0" : "")
        cellModel.value1 = (MKSBSwiftValue.int(dataModel.pcbaStatus) == 1 ? "1" : "")
        cellModel.value2 = (MKSBSwiftValue.int(dataModel.pcbaStatus) == 2 ? "2" : "")
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "GPS Positioning"
        cellModel.dataList = gpsPositioningList
        cellModel.buttonLabelFont = MKFont.font(11)
        cellModel.dataListIndex = dataModel.gpsPositioning
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSBSwiftBatteryInfoCellModel()
        cellModel.workTimes = dataModel.workTimes
        cellModel.advCount = dataModel.advCount
        cellModel.flashOperationCount = dataModel.flashOperationCount
        cellModel.axisWakeupTimes = dataModel.axisWakeupTimes
        cellModel.blePostionTimes = dataModel.blePostionTimes
        cellModel.wifiPostionTimes = dataModel.wifiPostionTimes
        cellModel.gpsPostionTimes = dataModel.gpsPostionTimes
        cellModel.loraSendCount = dataModel.loraSendCount
        cellModel.loraPowerConsumption = dataModel.loraPowerConsumption
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftButtonMsgCellModel()
        cellModel.index = 0
        cellModel.msg = "Battery Reset"
        cellModel.buttonTitle = "Reset"
        cellModel.noteMsg = "*After replace with the new battery, need to click \"Reset\", otherwise the low power prompt will be unnormal."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Motor State"
        cellModel.rightMsg = (dataModel.motorState == 0 ? "Normal" : "Fault")
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftButtonMsgCellModel()
        cellModel.index = 1
        cellModel.msg = "Reset Motor State"
        cellModel.buttonTitle = "Reset"
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftDeviceInfoCellModel()
        cellModel.leftMsg = "HW Version"
        cellModel.rightMsg = (dataModel.hwVersion == 1 ? "Traditional GPS module Supported" : "No")
        section7List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Selftest Interface"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKSBSwiftSelftestController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 60
        }
        if indexPath.section == 3 {
            return 300
        }
        if indexPath.section == 4 {
            let cellModel = section4List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 7 {
            let cellModel = section7List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 6 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKSBSwiftSelftestController: UITableViewDataSource {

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
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
        }
        if section == 5 {
            return section5List.count
        }
        if section == 6 {
            return section6List.count
        }
        if section == 7 {
            return section7List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSBSwiftSelftestCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSBSwiftPCBAStatusCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSBSwiftBatteryInfoCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftButtonMsgCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftButtonMsgCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftDeviceInfoCell.initCellWithTableView(tableView)
        cell.dataModel = section7List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
extension MKSBSwiftSelftestController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // GPS Positioning
            configGPSPositioning(dataListIndex)
            return
        }
    }
}

// MARK: - MKSwiftButtonMsgCellDelegate
/// 右侧按钮点击事件
extension MKSBSwiftSelftestController: MKSwiftButtonMsgCellDelegate {

    public func mk_buttonMsgCellButtonPressed(_ index: Int) {
        if index == 0 {
            // Battery Reset
            batteryReset()
            return
        }
        if index == 1 {
            // Reset Motor State
            resetMotorState()
            return
        }
    }
}
