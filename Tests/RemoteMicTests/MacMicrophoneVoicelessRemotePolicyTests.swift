import Testing
@testable import RemoteMic

@Suite("Mac microphone voiceless remote auto-engage policy")
struct MacMicrophoneVoicelessRemotePolicyTests {
    @Test func voicelessFirstGenAutoEngagesWhenIdle() {
        #expect(MacMicrophoneVoicelessRemotePolicy.shouldAutoEngage(
            model: .da14580, isStreaming: false, macMicrophoneEnabled: false
        ))
    }

    @Test func nonXiaomiModelsNeverAutoEngage() {
        for model in [
            XiaomiRemoteModel.appleSiriRemoteA2540,
            .appleSiriRemoteA2854,
            .chromecastVoiceRemote,
            .unknown,
        ] {
            #expect(!MacMicrophoneVoicelessRemotePolicy.shouldAutoEngage(
                model: model, isStreaming: false, macMicrophoneEnabled: false
            ))
        }
    }

    @Test func busyOrAlreadyEnabledNeverReEngages() {
        // 重复 `.ready` 事件或首连/重连两个挂点先后到达时不得重复切会话。
        #expect(!MacMicrophoneVoicelessRemotePolicy.shouldAutoEngage(
            model: .da14580, isStreaming: false, macMicrophoneEnabled: true
        ))
        #expect(!MacMicrophoneVoicelessRemotePolicy.shouldAutoEngage(
            model: .da14580, isStreaming: true, macMicrophoneEnabled: false
        ))
    }
}
