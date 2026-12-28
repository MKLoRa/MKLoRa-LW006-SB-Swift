//
//  MKSBSwiftManDownController.swift
//  MKLoRaWANSwiftSB
//
//  ManDown Detection 页（对应 OC `MKSBManDownController`）
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKSBSwiftManDownController: MKSwiftBaseViewController, UITableViewDelegate {

    /// V1/V2 协议数据源，按设备连接时的协议版本选择
    private lazy var dataModel: MKSBSwiftManDownModel = {
        if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
            return MKSBSwiftManDownV2Model()
        }
        return MKSBSwiftManDownModel()
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextFieldCellModel] = []

    private var section4List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        configDataToDevice()
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 4 {
            let cellModel = section4List[indexPath.row]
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
        loadSection3Datas()
        loadSection4Datas()

        for _ in 0 ..< 5 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Man Down Detection"
        cellModel.isOn = dataModel.detection
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Detection Timeout"
        cellModel.textPlaceholder = "1~120"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 3
        cellModel.unit = "Mins"
        cellModel.textFieldValue = dataModel.timeout
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Positioning Strategy"
        cellModel.dataList = ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
        cellModel.dataListIndex = dataModel.strategy
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 1
        cellModel.msg = "Report Interval"
        cellModel.textPlaceholder = "10~600"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 3
        cellModel.unit = "s"
        cellModel.textFieldValue = dataModel.interval
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Notify Event On Man Down Start"
        cellModel1.isOn = dataModel.start
        section4List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 2
        cellModel2.msg = "Notify Event On Man Down End"
        cellModel2.isOn = dataModel.end
        section4List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "ManDown Detection"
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
extension MKSBSwiftManDownController: UITableViewDataSource {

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
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section4List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKSBSwiftManDownController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Man Down Detection
            dataModel.detection = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Notify Event On Man Down Start
            dataModel.start = isOn
            let cellModel = section4List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 2 {
            // Notify Event On Man Down End
            dataModel.end = isOn
            let cellModel = section4List[1]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField 内容发生改变时的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - textValue: 当前 textField 的值
extension MKSBSwiftManDownController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Detection Timeout
            dataModel.timeout = textValue
            let cellModel = section1List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 1 {
            // Report Interval
            dataModel.interval = textValue
            let cellModel = section3List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
///   - value: dataList[dataListIndex]
extension MKSBSwiftManDownController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Positioning Strategy
            dataModel.strategy = dataListIndex
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}
