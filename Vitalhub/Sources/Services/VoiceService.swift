import Foundation
import AVFoundation
import Speech

class VoiceService: NSObject, ObservableObject, SFSpeechRecognizerDelegate {
    static let shared = VoiceService()

    // ElevenLabs Configuration
    // 🛡️ Sentinel: API keys should never be hardcoded in source files.
    // Retrieved from Info.plist via Bundle.main.infoDictionary to avoid exposing secrets.
    private var apiKey: String? {
        Bundle.main.infoDictionary?["ELEVENLABS_API_KEY"] as? String
    }
    private let voiceID = "21m00Tcm4TlvDq8ikWAM"
    private let baseURL = "https://api.elevenlabs.io/v1/text-to-speech"

    private var audioPlayer: AVAudioPlayer?
    @Published var isSpeaking: Bool = false

    // Speech Recognition Configuration
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    @Published var isListening: Bool = false
    @Published var transcribedText: String = ""

    override private init() {
        super.init()
        speechRecognizer?.delegate = self
        requestSpeechAuthorization()
    }

    // MARK: - Text to Speech (ElevenLabs)

    func speak(text: String) {
        // Stop listening if we are about to speak
        if isListening {
            stopListening()
        }

        // 🛡️ Sentinel: Fail securely if the API key is missing.
        guard let key = apiKey, !key.isEmpty else {
            print("Missing API Key for ElevenLabs.")
            return
        }

        guard let url = URL(string: "\(baseURL)/\(voiceID)") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue(key, forHTTPHeaderField: "xi-api-key")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue("audio/mpeg", forHTTPHeaderField: "Accept")

        let body: [String: Any] = [
            "text": text,
            "model_id": "eleven_monolingual_v1",
            "voice_settings": [
                "stability": 0.5,
                "similarity_boost": 0.5
            ]
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            print("Failed to serialize TTS request: \(error)")
            return
        }

        DispatchQueue.main.async {
            self.isSpeaking = true
        }

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isSpeaking = false
            }

            if let error = error {
                print("TTS Error: \(error)")
                return
            }

            guard let data = data else { return }

            DispatchQueue.main.async {
                self?.playAudio(data: data)
            }
        }.resume()
    }

    private func playAudio(data: Data) {
        do {
            audioPlayer = try AVAudioPlayer(data: data)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            isSpeaking = true

            DispatchQueue.main.asyncAfter(deadline: .now() + (audioPlayer?.duration ?? 0)) {
                self.isSpeaking = false
            }

        } catch {
            print("Failed to play audio: \(error)")
        }
    }

    // MARK: - Speech to Text (SFSpeechRecognizer)

    func requestSpeechAuthorization() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            // Handle authorization status if needed
        }
    }

    func startListening() throws {
        if recognitionTask != nil {
            recognitionTask?.cancel()
            recognitionTask = nil
        }

        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()

        let inputNode = audioEngine.inputNode
        guard let recognitionRequest = recognitionRequest else {
            fatalError("Unable to create an SFSpeechAudioBufferRecognitionRequest object")
        }

        recognitionRequest.shouldReportPartialResults = true

        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            var isFinal = false

            if let result = result {
                DispatchQueue.main.async {
                    self?.transcribedText = result.bestTranscription.formattedString
                }
                isFinal = result.isFinal
            }

            if error != nil || isFinal {
                self?.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                self?.recognitionRequest = nil
                self?.recognitionTask = nil
                self?.isListening = false
            }
        }

        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { (buffer, when) in
            self.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        DispatchQueue.main.async {
            self.isListening = true
            self.transcribedText = ""
        }
    }

    func stopListening() {
        audioEngine.stop()
        recognitionRequest?.endAudio()
        isListening = false
    }
}
