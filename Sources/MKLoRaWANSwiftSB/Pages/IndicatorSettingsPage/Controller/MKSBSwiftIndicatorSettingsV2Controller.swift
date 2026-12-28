//
//  MKSBSwiftIndicatorSettingsV2Controller.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）指示灯设置页面
//  对应 OC `MKSBIndicatorSettingsV2Controller`
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKSBSwiftIndicatorSettingsV2Controller: MKSwiftBaseViewController, UITableViewDelegate {

    private lazy var dataModel: MKSBSwiftIndicatorSettingsV2Model = MKSBSwiftIndicatorSettingsV2Model()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        configDataToDevice()
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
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

    private func configDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSectionDatas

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
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Device State"
        cellModel1.isOn = dataModel.deviceState
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Low-power"
        cellModel2.isOn = dataModel.lowPower
        section0List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Charging"
        cellModel3.isOn = dataModel.charging
        section0List.append(cellModel3)

        let cellModel4 = MKSwiftTextSwitchCellModel()
        cellModel4.index = 3
        cellModel4.msg = "Full Charge"
        cellModel4.isOn = dataModel.fullCharge
        section0List.append(cellModel4)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 4
        cellModel1.msg = "Bluetooth Connection"
        cellModel1.isOn = dataModel.bluetoothConnection
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 5
        cellModel2.msg = "Network Check"
        cellModel2.isOn = dataModel.networkCheck
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 6
        cellModel1.msg = "In Fix"
        cellModel1.isOn = dataModel.inFix
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 7
        cellModel2.msg = "Fix Successful"
        cellModel2.isOn = dataModel.fixSuccessful
        section2List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 8
        cellModel3.msg = "Fail To Fix"
        cellModel3.isOn = dataModel.failToFix
        section2List.append(cellModel3)

        let cellModel4 = MKSwiftTextSwitchCellModel()
        cellModel4.index = 9
        cellModel4.msg = "Alert Alarm"
        cellModel4.isOn = dataModel.alertAlarm
        section2List.append(cellModel4)

        let cellModel5 = MKSwiftTextSwitchCellModel()
        cellModel5.index = 10
        cellModel5.msg = "SOS Alarm"
        cellModel5.isOn = dataModel.sosAlarm
        section2List.append(cellModel5)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Indicator Settings"
        rightButton.setImage(MKSBSwiftResource.icon(name: "sb_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDataSource
extension MKSBSwiftIndicatorSettingsV2Controller: UITableViewDataSource {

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
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        if indexPath.section == 0 {
            cell.dataModel = section0List[indexPath.row]
        } else if indexPath.section == 1 {
            cell.dataModel = section1List[indexPath.row]
        } else if indexPath.section == 2 {
            cell.dataModel = section2List[indexPath.row]
        }
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKSBSwiftIndicatorSettingsV2Controller: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Device State
            dataModel.deviceState = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Low-power
            dataModel.lowPower = isOn
            let cellModel = section0List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 2 {
            // Charging
            dataModel.charging = isOn
            let cellModel = section0List[2]
            cellModel.isOn = isOn
            return
        }
        if index == 3 {
            // Full Charge
            dataModel.fullCharge = isOn
            let cellModel = section0List[3]
            cellModel.isOn = isOn
            return
        }
        if index == 4 {
            // Bluetooth Connection
            dataModel.bluetoothConnection = isOn
            let cellModel = section1List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 5 {
            // Network Check
            dataModel.networkCheck = isOn
            let cellModel = section1List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 6 {
            // In Fix
            dataModel.inFix = isOn
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 7 {
            // Fix Successful
            dataModel.fixSuccessful = isOn
            let cellModel = section2List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 8 {
            // Fail To Fix
            dataModel.failToFix = isOn
            let cellModel = section2List[2]
            cellModel.isOn = isOn
            return
        }
        if index == 9 {
            // Alert Alarm
            dataModel.alertAlarm = isOn
            let cellModel = section2List[3]
            cellModel.isOn = isOn
            return
        }
        if index == 10 {
            // SOS Alarm
            dataModel.sosAlarm = isOn
            let cellModel = section2List[4]
            cellModel.isOn = isOn
            return
        }
    }
}
