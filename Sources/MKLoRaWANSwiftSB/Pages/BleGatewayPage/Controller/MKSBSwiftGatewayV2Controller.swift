//
//  MKSBSwiftGatewayV2Controller.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）Bluetooth Gateway Settings 页面
//  网关策略(0x0701)在 Scan&Report Strategies 页面配置，本页面只配置 0x0702~0x0705
//  对应 OC `MKSBGatewayV2Controller`
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKSBSwiftGatewayV2Controller: MKSwiftBaseViewController, UITableViewDelegate {

    private lazy var dataModel: MKSBSwiftGatewaySettingV2Model = MKSBSwiftGatewaySettingV2Model()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    private var section2List: [MKSwiftNormalTextCellModel] = []

    private var section3List: [MKSwiftTextButtonCellModel] = []

    private var section4List: [MKSwiftTextButtonCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var section6List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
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

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 3 {
            let cellModel = section3List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(UIScreen.main.bounds.width)
        }
        if indexPath.section == 4 {
            let cellModel = section4List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(UIScreen.main.bounds.width)
        }
        if indexPath.section == 5 {
            let cellModel = section5List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(UIScreen.main.bounds.width)
        }
        if indexPath.section == 6 {
            let cellModel = section6List[indexPath.row]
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
        if indexPath.section == 0, indexPath.row == 0 {
            // Scan & Report Strategy
            let controller = MKLoRaSwiftScanReportController()
            controller.pageProtocol = MKSBSwiftGatewayScanReportV2Model()
            navigationController?.pushViewController(controller, animated: true)
            return
        }
        if indexPath.section == 1, indexPath.row == 0 {
            // Bluetooth Filter Settings
            let controller = MKSBSwiftGatewayFilterV2Controller()
            navigationController?.pushViewController(controller, animated: true)
            return
        }
        if indexPath.section == 2, indexPath.row == 0 {
            // Payload Contents Selection
            let controller = MKLoRaSwiftPayloadContentController()
            controller.pageProtocol = MKSBSwiftGatewayPayloadContentV2Model()
            navigationController?.pushViewController(controller, animated: true)
            return
        }
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellDatas()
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

    private func updateCellDatas() {
        let filterModel = section3List[0]
        filterModel.dataListIndex = dataModel.filter

        let retainModel = section4List[0]
        retainModel.dataListIndex = dataModel.retainStrategy

        let lengthModel = section5List[0]
        // 设备返回 115/242，页面按 0/1 展示
        lengthModel.dataListIndex = (dataModel.maxLength == 242 ? 1 : 0)

        let bxpModel = section6List[0]
        bxpModel.isOn = dataModel.bxpSeparateReport

        tableView.reloadData()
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

        for _ in 0 ..< 7 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Scan & Report Strategy"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Bluetooth Filter Settings"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Payload Contents Selection"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Duplicate Data Filter"
        cellModel.buttonLabelFont = MKFont.font(12)
        cellModel.dataList = ["None", "MAC", "MAC+Type", "MAC+RAW Data"]
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Data Retention Strategy"
        cellModel.buttonLabelFont = MKFont.font(12)
        cellModel.dataList = ["Current Cycle Priority", "Next Cycle Priority"]
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "Report Data Max Length"
        cellModel.buttonLabelFont = MKFont.font(12)
        cellModel.dataList = ["Level 1 (115 Bytes)", "Level 2 (242 Bytes)"]
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "BXP Device Separate Report"
        section6List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Bluetooth Gateway Settings"
        rightButton.setImage(MKSBSwiftResource.icon(name: "sb_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDataSource
extension MKSBSwiftGatewayV2Controller: UITableViewDataSource {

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
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section6List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
///   - value: dataList[dataListIndex]
extension MKSBSwiftGatewayV2Controller: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Duplicate Data Filter
            dataModel.filter = dataListIndex
            let cellModel = section3List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 1 {
            // Data Retention Strategy
            dataModel.retainStrategy = dataListIndex
            let cellModel = section4List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 2 {
            // Report Data Max Length，dataListIndex 0 对应 115 字节，1 对应 242 字节
            dataModel.maxLength = (dataListIndex == 0 ? 115 : 242)
            let cellModel = section5List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKSBSwiftGatewayV2Controller: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // BXP Device Separate Report
            dataModel.bxpSeparateReport = isOn
            let cellModel = section6List[0]
            cellModel.isOn = isOn
            return
        }
    }
}
