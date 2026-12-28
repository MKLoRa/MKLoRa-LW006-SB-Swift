//
//  MKSBSwiftDeviceSettingController.swift
//  MKLoRaWANSwiftSB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Device Settings 页（对应 OC `MKSBDeviceSettingController`）
public class MKSBSwiftDeviceSettingController: MKSwiftBaseViewController {

    private lazy var dataModel: MKSBSwiftDeviceSettingModel = MKSBSwiftDeviceSettingModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// Local Data Sync
    private var section0List: [MKSwiftNormalTextCellModel] = []

    /// Current Time Zone
    private var section1List: [MKSwiftTextButtonCellModel] = []

    /// Low Power Prompt
    private var section2List: [MKSwiftTextButtonCellModel] = []

    /// Low-power Payload
    private var section3List: [MKSwiftTextSwitchCellModel] = []

    /// Buzzer
    private var section4List: [MKSwiftTextButtonCellModel] = []

    /// Vibration Intensity
    private var section5List: [MKSwiftTextButtonCellModel] = []

    /// ON/OFF Settings
    private var section6List: [MKSwiftNormalTextCellModel] = []

    /// Indicator Settings
    private var section7List: [MKSwiftNormalTextCellModel] = []

    /// Factory Reset
    private var section8List: [MKSwiftNormalTextCellModel] = []

    /// Device Information
    private var section9List: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let timeZoneList = ["UTC-12:00", "UTC-11:30", "UTC-11:00", "UTC-10:30", "UTC-10:00", "UTC-09:30",
                                "UTC-09:00", "UTC-08:30", "UTC-08:00", "UTC-07:30", "UTC-07:00", "UTC-06:30",
                                "UTC-06:00", "UTC-05:30", "UTC-05:00", "UTC-04:30", "UTC-04:00", "UTC-03:30",
                                "UTC-03:00", "UTC-02:30", "UTC-02:00", "UTC-01:30", "UTC-01:00", "UTC-00:30",
                                "UTC+00:00", "UTC+00:30", "UTC+01:00", "UTC+01:30", "UTC+02:00", "UTC+02:30",
                                "UTC+03:00", "UTC+03:30", "UTC+04:00", "UTC+04:30", "UTC+05:00", "UTC+05:30",
                                "UTC+06:00", "UTC+06:30", "UTC+07:00", "UTC+07:30", "UTC+08:00", "UTC+08:30",
                                "UTC+09:00", "UTC+09:30", "UTC+10:00", "UTC+10:30", "UTC+11:00", "UTC+11:30",
                                "UTC+12:00", "UTC+12:30", "UTC+13:00", "UTC+13:30", "UTC+14:00"]

    private let promptList = ["10%", "20%", "30%", "40%", "50%", "60%"]

    private let buzzerList = ["No", "Alarm", "Normal"]

    private let vibrationList = ["No", "Low", "Medium", "High"]

    deinit {
        print("MKSBSwiftDeviceSettingController销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_sb_popToRootViewControllerNotification, object: nil)
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellStates()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configCurrentTimeZone(_ index: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_configTimeZone(index - 24, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section1List[0]
            cellModel.dataListIndex = index
            self.dataModel.timeZone = index
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(1, with: .none)
        })
    }

    private func configLowPowerPrompt(_ index: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_configLowPowerPrompt(MKSBSwiftLowPowerPrompt(rawValue: index) ?? .tenPercent,
                                                   sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section2List[0]
            cellModel.dataListIndex = index
            cellModel.noteMsg = String(format: "*When the battery is less than or equal to %@, the green LED will flash once every 10 seconds.",
                                       self.promptList[index])
            self.dataModel.prompt = index
            self.tableView.mk_reloadSection(2, with: .none)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(2, with: .none)
        })
    }

    private func configBuzzerType(_ index: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_configBuzzerSoundType(MKSBSwiftBuzzerSoundType(rawValue: index) ?? .no,
                                                    sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section4List[0]
            cellModel.dataListIndex = index
            self.dataModel.buzzer = index
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(4, with: .none)
        })
    }

    private func configVibrationIntensity(_ index: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_configVibrationIntensity(MKSBSwiftVibrationIntensity(rawValue: index) ?? .no,
                                                       sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section5List[0]
            cellModel.dataListIndex = index
            self.dataModel.vibration = index
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(5, with: .none)
        })
    }

    private func configLowPowerPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_configLowPowerPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section3List[0]
            cellModel.isOn = isOn
            self.dataModel.lowPowerPayload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(0, inSection: 3, with: .none)
        })
    }

    private func updateCellStates() {
        let timeZoneModel = section1List[0]
        timeZoneModel.dataListIndex = dataModel.timeZone

        let promptModel = section2List[0]
        promptModel.noteMsg = String(format: "*When the battery is less than or equal to %@, the green LED will flash once every 10 seconds.",
                                     promptList[dataModel.prompt])
        promptModel.dataListIndex = dataModel.prompt

        let lowPowerPayloadModel = section3List[0]
        lowPowerPayloadModel.isOn = dataModel.lowPowerPayload

        let buzzerModel = section4List[0]
        buzzerModel.dataListIndex = dataModel.buzzer

        let intensityModel = section5List[0]
        intensityModel.dataListIndex = dataModel.vibration

        tableView.reloadData()

        // 让 MKPickView 消失
        NotificationCenter.default.post(name: Notification.Name("mk_swift_dismissPickView"),
                                        object: nil,
                                        userInfo: nil)
    }

    // MARK: - 恢复出厂设置

    private func factoryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {})

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendResetCommandToDevice()
        })

        let msg = "After factory reset,all the data will be reseted to the factory values."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Factory Reset",
                            message: msg,
                            notificationName: Notification.Name.mk_sb_needDismissAlert.rawValue)
    }

    private func sendResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKSBSwiftInterface.sb_factoryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Factory reset successfully!Please reconnect the device.")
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
        loadSection8Datas()
        loadSection9Datas()

        for _ in 0 ..< 10 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Local Data Sync"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Current Time Zone"
        cellModel.dataList = timeZoneList
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Low Power Prompt"
        cellModel.dataList = promptList
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power Payload"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "Buzzer"
        cellModel.dataList = buzzerList
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 3
        cellModel.msg = "Vibration Intensity"
        cellModel.dataList = vibrationList
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "ON/OFF Settings"
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Indicator Settings"
        section7List.append(cellModel)
    }

    private func loadSection8Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Factory Reset"
        section8List.append(cellModel)
    }

    private func loadSection9Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Device Information"
        section9List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKSBSwiftDeviceSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 2 {
            return 90
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 3 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // Local Data Sync
            let vc = MKLoRaSwiftSynDataController()
            vc.pageProtocol = MKSBSwiftSynDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 6 && indexPath.row == 0 {
            // ON/OFF Settings
            let vc = MKSBSwiftOnOffSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 7 && indexPath.row == 0 {
            // Indicator Settings
            let vc = MKSBSwiftIndicatorSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 8 && indexPath.row == 0 {
            // 恢复出厂设置
            factoryReset()
            return
        }
        if indexPath.section == 9 && indexPath.row == 0 {
            // Device Information
            let vc = MKLoRaSwiftDeviceInfoController()
            if MKSBSwiftConnectModel.shared.protocolVersion == .v2 {
                // V2协议设备
                let model = MKSBSwiftDeviceInfoV2Model()
                model.deviceInfoController = vc
                vc.pageProtocol = model
            } else {
                let model = MKSBSwiftDeviceInfoModel()
                model.deviceInfoController = vc
                vc.pageProtocol = model
            }
            // SB 设备没有 Battery Consumption Information 入口
            vc.hideBatteryConsumption = true
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKSBSwiftDeviceSettingController: UITableViewDataSource {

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
        if section == 8 {
            return section8List.count
        }
        if section == 9 {
            return section9List.count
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
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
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
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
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
        if indexPath.section == 6 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            return cell
        }
        if indexPath.section == 8 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section8List[indexPath.row]
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section9List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
extension MKSBSwiftDeviceSettingController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Current Time Zone
            configCurrentTimeZone(dataListIndex)
            return
        }
        if index == 1 {
            // Low Power Prompt
            configLowPowerPrompt(dataListIndex)
            return
        }
        if index == 2 {
            // Buzzer
            configBuzzerType(dataListIndex)
            return
        }
        if index == 3 {
            // Vibration Intensity
            configVibrationIntensity(dataListIndex)
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
extension MKSBSwiftDeviceSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Low-power Payload
            configLowPowerPayload(isOn)
            return
        }
    }
}
