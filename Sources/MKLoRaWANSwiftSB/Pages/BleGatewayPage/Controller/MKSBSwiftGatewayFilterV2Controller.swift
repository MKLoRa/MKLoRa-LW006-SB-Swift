//
//  MKSBSwiftGatewayFilterV2Controller.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）蓝牙网关扫描过滤设置页面
//  对应 OC `MKSBGatewayFilterV2Controller`
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayFilterV2Controller: MKSwiftBaseViewController, UITableViewDelegate {

    private lazy var dataModel: MKSBSwiftGatewayFilterV2Model = MKSBSwiftGatewayFilterV2Model()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var section1List: [MKSwiftTextButtonCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            // RSSI 输入框所在 cell，包含标题和输入框
            return 60
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        30
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    // MARK: - interface

    private func readDatasFromDevice() {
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

    private func saveDataToDevice() {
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

    // MARK: - loadSections

    private func loadSectionDatas() {
        section0List.removeAll()
        section1List.removeAll()
        section2List.removeAll()
        headerList.removeAll()

        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        let titles = ["RSSI Filter Rule", "ADV Content Filter Logic", "Device Type Filter"]
        for title in titles {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerModel.text = title
            headerModel.msgTextFont = MKFont.font(13)
            headerList.append(headerModel)
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "RSSI Filter Rule"
        cellModel.textFieldValue = dataModel.rssi
        cellModel.textPlaceholder = "-127 ~ 0"
        // RSSI 为有符号数，需要使用默认输入类型才能输入"-"
        cellModel.textFieldType = .normal
        cellModel.maxLength = 4
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "ADV Content Filter Logic"
        cellModel.dataList = ["None", "MAC", "ADV Name", "RAW DATA", "ADV name&Raw data",
                              "MAC&ADV name&Raw data", "ADV name | Raw data"]
        cellModel.dataListIndex = dataModel.relationship
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let titleList = ["Other", "iBeacon", "EddyStone-UID", "EddyStone-URL", "EddyStone-TLM",
                         "BXP-ACC", "BXP-T&H", "BXP-T&S", "BXP-DeviceInfo", "BXP-Button",
                         "BXP-PIR", "BXP-TOF", "BXP-iBeacon", "NanoBeacon"]
        for (i, title) in titleList.enumerated() {
            let cellModel = MKSwiftTextSwitchCellModel()
            cellModel.index = i
            cellModel.msg = title
            if i < dataModel.deviceTypeList.count {
                cellModel.isOn = dataModel.deviceTypeList[i]
            }
            section2List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Bluetooth Filter Settings"
        setNavTitleFont(MKFont.font(15))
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
extension MKSBSwiftGatewayFilterV2Controller: UITableViewDataSource {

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
            // RSSI Filter Rule
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            // ADV Content Filter Logic
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        // Device Type Filter
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField 内容发生改变时的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - textValue: 当前 textField 的值
extension MKSBSwiftGatewayFilterV2Controller: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        // RSSI Filter Rule
        dataModel.rssi = textValue
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
///   - value: dataList[dataListIndex]
extension MKSBSwiftGatewayFilterV2Controller: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        // ADV Content Filter Logic
        dataModel.relationship = dataListIndex
        let cellModel = section1List[0]
        cellModel.dataListIndex = dataListIndex
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKSBSwiftGatewayFilterV2Controller: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index < 0 || index >= dataModel.deviceTypeList.count {
            return
        }
        dataModel.deviceTypeList[index] = isOn
    }
}
