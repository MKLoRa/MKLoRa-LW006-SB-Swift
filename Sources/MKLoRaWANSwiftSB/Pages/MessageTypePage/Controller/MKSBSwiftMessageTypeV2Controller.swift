//
//  MKSBSwiftMessageTypeV2Controller.swift
//  MKLoRaWANSwiftSB
//
//  LW006 协议 v2.0.3（CMD 占 2 字节）Message Type Settings 页面
//  对应 OC `MKSBMessageTypeV2Controller`
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKSBSwiftMessageTypeV2Controller: MKSwiftBaseViewController, UITableViewDelegate {

    private lazy var dataModel: MKSBSwiftMessageTypeV2Model = MKSBSwiftMessageTypeV2Model()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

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
        let cellModel = cellModel(with: indexPath)
        return cellModel.cellHeightWithContentWidth(UIScreen.main.bounds.width)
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
        headerList.removeAll()
        for _ in 0 ..< dataModel.dataList.count {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }
        tableView.reloadData()
    }

    private func cellModel(with indexPath: IndexPath) -> MKSwiftTextButtonCellModel {
        let item = dataModel.dataList[indexPath.section]
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = indexPath.section * 2 + indexPath.row
        if indexPath.row == 0 {
            cellModel.msg = "\(item.title) Type"
            cellModel.dataList = ["Unconfirmed", "Confirmed"]
            cellModel.dataListIndex = item.type
            return cellModel
        }
        cellModel.msg = "Max Retransmission Times"
        cellModel.dataList = ["0", "1", "2", "3"]
        cellModel.dataListIndex = item.maxTimes
        return cellModel
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Message Type Settings"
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
extension MKSBSwiftMessageTypeV2Controller: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let item = dataModel.dataList[section]
        // 只有确认帧时才显示最大重传次数
        return (item.type == 1 ? 2 : 1)
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
        cell.dataModel = cellModel(with: indexPath)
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
extension MKSBSwiftMessageTypeV2Controller: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        let section = index / 2
        let row = index % 2
        if section >= dataModel.dataList.count {
            return
        }
        let item = dataModel.dataList[section]
        if row == 0 {
            // Payload Type
            item.type = dataListIndex
            tableView.reloadSections(IndexSet(integer: section), with: .none)
            return
        }
        // Max Retransmission Times
        item.maxTimes = dataListIndex
    }
}
