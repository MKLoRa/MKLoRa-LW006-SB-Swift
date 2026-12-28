//
//  MKSBSwiftBatteryInfoCell.swift
//  MKLoRaWANSwiftSB
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model
public class MKSBSwiftBatteryInfoCellModel {

    /// 设备工作时间 (Unit: s)
    public var workTimes = ""

    /// 蓝牙广播次数
    public var advCount = ""

    /// Flash 操作次数
    public var flashOperationCount = ""

    /// 三轴唤醒次数
    public var axisWakeupTimes = ""

    /// 蓝牙定位次数
    public var blePostionTimes = ""

    /// WiFi 定位次数
    public var wifiPostionTimes = ""

    /// GPS 定位次数
    public var gpsPostionTimes = ""

    /// LoRaWAN 发送次数
    public var loraSendCount = ""

    /// LoRaWAN发送接收功耗 (Unit: mAS)
    public var loraPowerConsumption = ""

    public init() {}
}

// MARK: - Cell
/// Selftest 页电池信息 Cell（对应 OC `MKSBBatteryInfoCell`）
public class MKSBSwiftBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKSBSwiftBatteryInfoCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKSBSwiftBatteryInfoCell {
        let identifier = "MKSBSwiftBatteryInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKSBSwiftBatteryInfoCell {
            return cell
        }
        return MKSBSwiftBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(flashCountLabel)
        contentView.addSubview(axisPostionLabel)
        contentView.addSubview(blePostionLabel)
        contentView.addSubview(wifiPostionLabel)
        contentView.addSubview(gpsPostionLabel)
        contentView.addSubview(loraPowerLabel)
        contentView.addSubview(loraSendCountLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(10)
            make.height.equalTo(msgLabel.font.lineHeight)
        }
        workTimeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.height.equalTo(workTimeLabel.font.lineHeight)
        }
        advCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(workTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(advCountLabel.font.lineHeight)
        }
        flashCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(flashCountLabel.font.lineHeight)
        }
        axisPostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(flashCountLabel.snp.bottom).offset(10)
            make.height.equalTo(axisPostionLabel.font.lineHeight)
        }
        blePostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(axisPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(blePostionLabel.font.lineHeight)
        }
        wifiPostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(blePostionLabel.snp.bottom).offset(10)
            make.height.equalTo(wifiPostionLabel.font.lineHeight)
        }
        gpsPostionLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(wifiPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(gpsPostionLabel.font.lineHeight)
        }
        loraSendCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(gpsPostionLabel.snp.bottom).offset(10)
            make.height.equalTo(loraSendCountLabel.font.lineHeight)
        }
        loraPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(loraSendCountLabel.snp.bottom).offset(10)
            make.height.equalTo(loraPowerLabel.font.lineHeight)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }

        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        flashCountLabel.text = MKValid.safeString(dataModel.flashOperationCount) + " times"
        axisPostionLabel.text = MKValid.safeString(dataModel.axisWakeupTimes) + "ms"
        blePostionLabel.text = MKValid.safeString(dataModel.blePostionTimes) + "ms"
        wifiPostionLabel.text = MKValid.safeString(dataModel.wifiPostionTimes) + "ms"
        gpsPostionLabel.text = MKValid.safeString(dataModel.gpsPostionTimes) + "s"
        loraPowerLabel.text = MKValid.safeString(dataModel.loraPowerConsumption) + " mAS"
        loraSendCountLabel.text = MKValid.safeString(dataModel.loraSendCount) + " times"

        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.text = "Battery information:"
        return msgLabel
    }()

    private lazy var workTimeLabel = fetchValueLabel()

    private lazy var advCountLabel = fetchValueLabel()

    private lazy var flashCountLabel = fetchValueLabel()

    private lazy var axisPostionLabel = fetchValueLabel()

    private lazy var blePostionLabel = fetchValueLabel()

    private lazy var wifiPostionLabel = fetchValueLabel()

    private lazy var gpsPostionLabel = fetchValueLabel()

    private lazy var loraSendCountLabel = fetchValueLabel()

    private lazy var loraPowerLabel = fetchValueLabel()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }
}
