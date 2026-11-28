import Foundation
import Testing
@testable import RemoteMic

/// 这些用例把「每个接入的遥控器都有真机图」从口头约定变成 CI 门禁：
/// 目录是「支持哪些遥控器」的唯一事实源，新增一款型号如果忘了放图，这里会直接红。
@Suite("Voice remote catalog")
struct VoiceRemoteCatalogTests {

    @Test func everyCatalogEntryHasAPhotoResourceOnDisk() {
        // #filePath = <repo>/Tests/RemoteMicTests/VoiceRemoteCatalogTests.swift
        let repoRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()  // RemoteMicTests
            .deletingLastPathComponent()  // Tests
            .deletingLastPathComponent()  // repo root
        for entry in VoiceRemoteCatalog.entries {
            let path = repoRoot
                .appendingPathComponent("Resources/\(entry.photoResource).png")
                .path
            #expect(
                FileManager.default.fileExists(atPath: path),
                "型号 \(entry.model.rawValue) 声明的真机图不存在：Resources/\(entry.photoResource).png"
            )
        }
    }

    @Test func disModelNumbersAreUniqueAcrossEntries() {
        var seen: Set<String> = []
        for entry in VoiceRemoteCatalog.entries {
            for pattern in entry.disModelNumbers {
                #expect(
                    seen.insert(pattern).inserted,
                    "DIS 型号串 \(pattern) 在多个目录项里重复，会产生歧义"
                )
            }
        }
    }

    @Test func identificationMatchesCatalogForEveryEntry() {
        for entry in VoiceRemoteCatalog.entries {
            for pattern in entry.disModelNumbers {
                #expect(
                    XiaomiRemoteModel.identified(by: pattern) == entry.model,
                    "DIS 型号串 \(pattern) 应识别为 \(entry.model.rawValue)"
                )
            }
        }
    }

    @Test func identificationMatchesVerifiedHardware() {
        // 初代小米蓝牙语音遥控器（Dialog Semi 平台）DIS 报的是芯片型号 DA14580 而非产品型号
        // （2026-11-21 真机实测，广播名「Xiaomi Remote」、HID 厂商 0x2717/产品 0x32B2）。
        #expect(XiaomiRemoteModel.identified(by: "DA14580") == .da14580)
        #expect(XiaomiRemoteModel.identified(by: " da14580 ") == .da14580)
        // 非目录内型号串一律不映射（型号不猜）。
        #expect(XiaomiRemoteModel.identified(by: "RC001") == nil)
        #expect(XiaomiRemoteModel.identified(by: "RC003") == nil)
        #expect(XiaomiRemoteModel.identified(by: "ARN9") == nil)
        // 真机实测的未识别串（别的产品）必须返回 nil——识别不出就不采用。
        #expect(XiaomiRemoteModel.identified(by: "A0") == nil)
        #expect(XiaomiRemoteModel.identified(by: "A3") == nil)
        #expect(XiaomiRemoteModel.identified(by: "") == nil)
        #expect(XiaomiRemoteModel.identified(by: "   ") == nil)
    }

    @Test func photoResourceIsExplicitPerModelAndAbsentForUnrecognized() {
        // 每款型号显式声明自己的真机图，不默认套用别款。
        #expect(VoiceRemoteCatalog.photoResource(for: .da14580) == "DA14580-remote-photo")
        // 未识别型号 / 走私有包链路的型号：目录里没有，调用方必须显示占位。
        #expect(VoiceRemoteCatalog.photoResource(for: .unknown) == nil)
        #expect(VoiceRemoteCatalog.photoResource(for: .appleSiriRemoteA2854) == nil)
        #expect(VoiceRemoteCatalog.photoResource(for: .appleSiriRemoteA2540) == nil)
        #expect(VoiceRemoteCatalog.photoResource(for: .chromecastVoiceRemote) == nil)
    }

    @Test func displayButtonsMatchThePhysicalKeyLayoutOfEachModel() {
        // 初代 DA14580 没有 Menu 与 TV 键（2026-11-25 用户实机照片确认），
        // 界面按键清单即初代物理按键全集。
        let da14580 = VoiceRemoteCatalog.displayButtons(for: .da14580)
        #expect(Set(da14580) == Set(RemoteButton.xiaomiCases))
        #expect(!da14580.contains(.menu))
        #expect(!da14580.contains(.tv))
        // 未知型号不猜布局，退回初代全集。
        #expect(VoiceRemoteCatalog.displayButtons(for: .unknown) == RemoteButton.xiaomiCases)
        #expect(VoiceRemoteCatalog.displayButtons(for: nil) == RemoteButton.xiaomiCases)
    }

    @Test func advertisedNamesCoverEveryNameTheBridgeHasEverAdopted() {
        // 初代（DIS 报 DA14580）的实测广播名（2026-11-21）。
        #expect(VoiceRemoteCatalog.adoptedAdvertisedNames.contains("xiaomi remote"))
        // 已移除二代支持：二代/ARN9 广播名不得再出现在采用名单里。
        for name in ["mi rc", "小米蓝牙语音遥控器", "arn9", "xiaomi bluetooth remote 2"] {
            #expect(!VoiceRemoteCatalog.adoptedAdvertisedNames.contains(name))
        }
        // 别的产品的名字不得出现在采用名单里。
        #expect(!VoiceRemoteCatalog.adoptedAdvertisedNames.contains("chromecast remote"))
        #expect(!VoiceRemoteCatalog.adoptedAdvertisedNames.contains("chromecast"))
    }
}
