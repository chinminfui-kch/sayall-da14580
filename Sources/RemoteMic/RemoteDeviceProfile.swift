import Foundation

enum XiaomiRemoteModel: String, Codable, CaseIterable, Identifiable {
    /// 初代小米蓝牙语音遥控器。真机实测（2026-11-21）：广播名「Xiaomi Remote」、
    /// DIS 报芯片型号 DA14580（Dialog Semi）、HID 厂商 0x2717 / 产品 0x32B2，
    /// GATT 只有 DIS + 电池服务、无 ATVV 语音通道。
    case da14580
    case appleSiriRemoteA2854 = "apple_siri_remote_a2854"
    case appleSiriRemoteA2540 = "apple_siri_remote_a2540"
    /// Chromecast（Google Chromecast 语音遥控器）。与苹果遥控器同理，case 始终存在以保证
    /// 持久化数据在任何构建里都能解码；只有展示文案受私有包门禁控制。
    case chromecastVoiceRemote = "chromecast_voice_remote"
    case unknown

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)
        // The early Chromecast preview stored this spelling before the rename.
        if value == "chromecase_voice_remote" {
            self = .chromecastVoiceRemote
        } else if let model = Self(rawValue: value) {
            self = model
        } else {
            throw DecodingError.dataCorruptedError(
                in: container, debugDescription: "Unsupported remote model"
            )
        }
    }

    var id: String { rawValue }

    var localizationKey: String {
        switch self {
        case .da14580: return "remote.device.model.da14580"
        case .appleSiriRemoteA2854:
            return "remote.device.model.apple_siri_remote_a2854"
        case .appleSiriRemoteA2540:
            return "remote.device.model.apple_siri_remote_a2540"
        case .chromecastVoiceRemote:
            return "remote.device.model.chromecast_voice_remote"
        case .unknown: return "remote.device.model.unknown"
        }
    }

    var stableHardwareModelID: String? {
        switch self {
        case .da14580: "xiaomi-remote-da14580"
        case .appleSiriRemoteA2854: "apple-siri-remote-a2854"
        case .appleSiriRemoteA2540: "apple-siri-remote-a2540"
        case .chromecastVoiceRemote: "chromecast-voice-remote"
        case .unknown: nil
        }
    }

    var isAppleSiriRemote: Bool {
        self == .appleSiriRemoteA2854 || self == .appleSiriRemoteA2540
    }

    /// 该型号由 Chromecast 私有包的 HID 通道驱动，不走小米 HID 发现链路。
    var isChromecastRemote: Bool {
        self == .chromecastVoiceRemote
    }

    /// 该型号是否由私有包的专用链路驱动（苹果遥控器或 Chromecast）。
    /// 这类型号的档案不得被小米 HID 发现链路当成候选。
    var usesPrivateAdapter: Bool {
        isAppleSiriRemote || isChromecastRemote
    }

    /// 按 DIS 型号串识别型号。规则集中在 `VoiceRemoteCatalog`——这里不再单独写名单。
    static func identified(by modelNumber: String) -> XiaomiRemoteModel? {
        VoiceRemoteCatalog.entry(matchingDISModelNumber: modelNumber)?.model
    }

    /// 小米系 HID 链路遥控器：初代 DA14580 走厂商 0x2717 的键盘按键布局，
    /// HID 监控匹配、按键映射与 F5→Fn 语音键映射共用一套。
    var isXiaomiRemote: Bool {
        self == .da14580
    }
}

/// 小米遥控器家族的 HID 厂商 / 产品 ID。
///
/// HID 报告不携带型号，监控与语音键映射只能按 vendor + product 匹配；
/// 型号归属由 BLE 侧 DIS 型号串（`VoiceRemoteCatalog`）单独判定。
enum XiaomiRemoteHID {
    static let vendorID = 0x2717
    /// 初代 DA14580（2026-11-21 真机实测：ioreg ProductID=12978=0x32B2）。
    static let da14580ProductID = 0x32B2
    static let allProductIDs: [Int] = [da14580ProductID]
}

/// 目录条目：一款被验证过的遥控器。
///
/// App 内置每款遥控器的真机图与按键页，所以「支持 ATVV 桥」不等于「支持这款遥控器」：
/// 只有目录里有条目的型号才允许被采用，未收录的一律不采用。
struct VoiceRemoteCatalogEntry {
    /// 型号。
    let model: XiaomiRemoteModel
    /// 真机图资源名（不含扩展名）。每款都必须显式给图；共用必须显式声明，不允许默认套用别款。
    let photoResource: String
    /// 该型号的 DIS Model Number（0x180A / 0x2A24），大写、去首尾空白后匹配。
    let disModelNumbers: [String]
    /// 界面（按键验证网格、映射画布）上展示的按键清单。`nil` 表示完整的小米
    /// `xiaomiCases` 全集；按键布局不同的型号必须显式声明，不猜。
    var displayButtons: [RemoteButton]? = nil
}


/// 已验证遥控器目录：本 App 支持哪些遥控器的**唯一事实源**。
///
/// 准入、型号识别、真机图都必须从这里取，不允许各自另写一份名单——
/// 写成三份就会出现「某处漏收/误收，且只在特定配对状态下复现」的缺陷。
enum VoiceRemoteCatalog {
    static let entries: [VoiceRemoteCatalogEntry] = [
        // 初代小米蓝牙语音遥控器。真机实测（2026-11-21，Dialog Semi 平台）：
        // 广播名「Xiaomi Remote」，DIS Model Number 报的是芯片型号 DA14580 而非产品
        // 型号；GATT 只有 DIS + 电池两个服务，没有 ATVV 语音通道。HID 厂商 0x2717、
        // 产品 0x32B2，麦克风键同为 F5。语音收音走 Mac 麦克风，BLE 连接只承担设备
        // 身份与按键链路。
        // 按键布局与二代不同（2026-11-25 用户实机照片确认）：没有 Menu 与 TV 键，
        // D-pad 下一排是「返回、主页、麦克风」，因此界面按键清单显式声明。
        VoiceRemoteCatalogEntry(
            model: .da14580,
            photoResource: "DA14580-remote-photo",
            disModelNumbers: ["DA14580"],
            displayButtons: [
                .power, .up, .left, .ok, .right, .down,
                .back, .home, .volumeUp, .volumeDown,
            ]
        ),
    ]

    /// 本桥会考虑的广播名（设备自报，小写）。**只作连接前的辅助筛选**：
    /// 广播名与型号不是一一对应（真机实测：广播名「小米蓝牙语音遥控器」、DIS 报 RC003），
    /// 型号判定一律以 DIS 为准。
    static let adoptedAdvertisedNames: Set<String> = [
        // 初代小米蓝牙语音遥控器（DIS 报 DA14580）的实测广播名（2026-11-21）。
        "xiaomi remote",
    ]

    /// 按 DIS 型号串识别型号。`raw` 是设备上报的原始串，子串命中即认——
    /// 只有目录里登记的型号串才会命中，登记之外的（如 ARN9）返回 nil，型号不猜。
    static func entry(matchingDISModelNumber raw: String) -> VoiceRemoteCatalogEntry? {
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !normalized.isEmpty else { return nil }
        return entries.first { entry in
            entry.disModelNumbers.contains { normalized.contains($0) }
        }
    }

    /// 该型号应该用的真机图资源名；目录里没有这个型号（包括 `.unknown`）返回 nil，
    /// 调用方必须显示「未识别」占位，不允许套用任何真机图。
    static func photoResource(for model: XiaomiRemoteModel) -> String? {
        entries.first { $0.model == model }?.photoResource
    }

    /// 界面上展示的按键清单：条目显式声明则用它的，否则退回小米全集。
    /// 目录里没有的型号（含 `.unknown`）返回 `xiaomiCases`——它们没有按键页可显示。
    static func displayButtons(for model: XiaomiRemoteModel?) -> [RemoteButton] {
        entries.first { $0.model == model ?? .unknown }?.displayButtons
            ?? RemoteButton.xiaomiCases
    }
}

enum RemotePowerState: Equatable {
    case onBattery
    case externalPower
    case charging
    case unknown

    var logValue: String {
        switch self {
        case .onBattery: return "on_battery"
        case .externalPower: return "external_power"
        case .charging: return "charging"
        case .unknown: return "unknown"
        }
    }

    static func decodeBatteryLevelStatus(_ data: Data) -> RemotePowerState? {
        guard data.count >= 3 else { return nil }
        let powerState = UInt16(data[data.startIndex + 1]) |
            UInt16(data[data.startIndex + 2]) << 8
        let batteryPresent = powerState & 0x0001 == 0x0001
        guard batteryPresent else { return .unknown }

        let wiredExternalPower = (powerState >> 1) & 0x0003
        let wirelessExternalPower = (powerState >> 3) & 0x0003
        let chargeState = (powerState >> 5) & 0x0003

        if chargeState == 0x0001 {
            return .charging
        }
        if wiredExternalPower == 0x0001 || wirelessExternalPower == 0x0001 {
            return .externalPower
        }
        if wiredExternalPower == 0 && wirelessExternalPower == 0 {
            return .onBattery
        }
        return .unknown
    }
}

struct RemoteDeviceMappings: Codable, Equatable {
    var buttonBindings: [String: ButtonAction]
    var buttonShortcuts: [String: CustomKeyboardShortcut]
    var buttonApplicationProfileIDs: [String: UUID]?
    var secondaryButtonBindings: [String: [String: ConfiguredButtonAction]]
    var buttonRapidPressEnabled: [String: Bool]?
    var interactionSettings: RemoteButtonInteractionSettings?

    init(
        buttonBindings: [RemoteButton: ButtonAction],
        buttonShortcuts: [RemoteButton: CustomKeyboardShortcut],
        buttonApplicationProfileIDs: [RemoteButton: UUID] = [:],
        secondaryButtonBindings: [RemoteButton: [ButtonTrigger: ConfiguredButtonAction]],
        buttonRapidPressEnabled: [RemoteButton: Bool] = [:],
        interactionSettings: RemoteButtonInteractionSettings? = nil
    ) {
        self.interactionSettings = interactionSettings
        self.buttonBindings = Dictionary(
            uniqueKeysWithValues: buttonBindings.map { ($0.key.rawValue, $0.value) }
        )
        self.buttonShortcuts = Dictionary(
            uniqueKeysWithValues: buttonShortcuts.map { ($0.key.rawValue, $0.value) }
        )
        let applicationProfileIDs = Dictionary(
            uniqueKeysWithValues: buttonApplicationProfileIDs.map { ($0.key.rawValue, $0.value) }
        )
        self.buttonApplicationProfileIDs = applicationProfileIDs.isEmpty ? nil : applicationProfileIDs
        self.secondaryButtonBindings = Dictionary(
            uniqueKeysWithValues: secondaryButtonBindings.map { button, bindings in
                (
                    button.rawValue,
                    Dictionary(uniqueKeysWithValues: bindings.map { ($0.key.rawValue, $0.value) })
                )
            }
        )
        let rapidPressEnabled = Dictionary(
            uniqueKeysWithValues: buttonRapidPressEnabled
                .filter { $0.value }
                .map { ($0.key.rawValue, $0.value) }
        )
        self.buttonRapidPressEnabled = rapidPressEnabled.isEmpty ? nil : rapidPressEnabled
    }

    var parsedButtonBindings: [RemoteButton: ButtonAction] {
        Dictionary(uniqueKeysWithValues: buttonBindings.compactMap { key, value in
            RemoteButton(rawValue: key).map { ($0, value) }
        })
    }

    var parsedButtonShortcuts: [RemoteButton: CustomKeyboardShortcut] {
        Dictionary(uniqueKeysWithValues: buttonShortcuts.compactMap { key, value in
            RemoteButton(rawValue: key).map { ($0, value) }
        })
    }

    var parsedButtonApplicationProfileIDs: [RemoteButton: UUID] {
        Dictionary(uniqueKeysWithValues: (buttonApplicationProfileIDs ?? [:]).compactMap { key, value in
            RemoteButton(rawValue: key).map { ($0, value) }
        })
    }

    var parsedButtonRapidPressEnabled: [RemoteButton: Bool] {
        Dictionary(uniqueKeysWithValues: (buttonRapidPressEnabled ?? [:]).compactMap { key, value in
            RemoteButton(rawValue: key).map { ($0, value) }
        })
    }

    var parsedSecondaryButtonBindings: [RemoteButton: [ButtonTrigger: ConfiguredButtonAction]] {
        Dictionary(uniqueKeysWithValues: secondaryButtonBindings.compactMap { buttonKey, bindings in
            guard let button = RemoteButton(rawValue: buttonKey) else { return nil }
            let parsed = Dictionary(uniqueKeysWithValues: bindings.compactMap { triggerKey, value in
                ButtonTrigger(rawValue: triggerKey).map { ($0, value) }
            })
            return parsed.isEmpty ? nil : (button, parsed)
        })
    }
}

struct RemoteDeviceProfile: Codable, Equatable, Identifiable {
    let id: UUID
    var model: XiaomiRemoteModel
    var customName: String
    /// Last non-serial system name, used for offline display only.
    var lastKnownBluetoothName: String?
    var bluetoothIdentifier: UUID?
    var hidFingerprint: String?
    /// 序列号的单向摘要（见 `RemoteDeviceIdentity`）。序列号本身不落盘；
    /// 指纹会随接口/配对变化，这一项才是同一台遥控器的稳定身份。
    var hardwareIdentity: String?
    var mappings: RemoteDeviceMappings

    var displayNameFallbackKey: String { model.localizationKey }

    init(
        id: UUID = UUID(),
        model: XiaomiRemoteModel = .unknown,
        customName: String = "",
        lastKnownBluetoothName: String? = nil,
        bluetoothIdentifier: UUID? = nil,
        hidFingerprint: String? = nil,
        hardwareIdentity: String? = nil,
        mappings: RemoteDeviceMappings
    ) {
        self.id = id
        self.model = model
        self.customName = customName
        self.lastKnownBluetoothName = lastKnownBluetoothName
        self.bluetoothIdentifier = bluetoothIdentifier
        self.hidFingerprint = hidFingerprint
        self.hardwareIdentity = hardwareIdentity
        self.mappings = mappings
    }
}
