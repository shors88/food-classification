import AVFoundation

/// Reads text out loud with the voice built into iOS.
@MainActor
final class Speaker {
    static let shared = Speaker()
    /// The Settings key for the "Slow" voice speed.
    static let slowVoiceKey = "slowVoice"

    private let synthesizer = AVSpeechSynthesizer()

    private init() {
        // .playback lets the voice play even when the ringer switch is on silent.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
    }

    func speak(_ text: String) {
        stop()
        try? AVAudioSession.sharedInstance().setActive(true)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        // Normal is already a little slower than the iPhone's usual voice, so it's easier to follow.
        // "Slow" (chosen by a grown-up in Settings) slows it down more, for children who need extra time.
        let slow = UserDefaults.standard.bool(forKey: Self.slowVoiceKey)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (slow ? 0.7 : 0.9)
        utterance.pitchMultiplier = 1.1
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }
}
