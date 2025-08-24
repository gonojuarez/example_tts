import AVFoundation

class AudioConverter: NSObject,AVSpeechSynthesizerDelegate {
    private var speechSynthesizer: AVSpeechSynthesizer?
    private var flutterResult: FlutterResult?
    private var audioFile: AVAudioFile?
    
    func synthesizeAndExport(text: String, result: @escaping FlutterResult) {
        self.flutterResult = result
        self.speechSynthesizer = AVSpeechSynthesizer()
        self.speechSynthesizer?.delegate = self
        
        let utterance = AVSpeechUtterance(string: text)
        let outputFileName = "tts_output_\(UUID().uuidString).m4a"
        let outputUrl = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(outputFileName)
        
        // Attempt to remove old file if it exists
        try? FileManager.default.removeItem(at: outputUrl)
        
        self.speechSynthesizer?.write(utterance) { (buffer: AVAudioBuffer) in
            guard let pcmBuffer = buffer as? AVAudioPCMBuffer else {
                self.flutterResult?(FlutterError(code: "TTS_ERROR", message: "Invalid buffer type", details: nil))
                return
            }
            
            // --- FIX: The Core Logic ---
            // 1. Create the audio file ONCE when the first buffer arrives.
            if self.audioFile == nil {
                do {
                    self.audioFile = try AVAudioFile(forWriting: outputUrl, settings: pcmBuffer.format.settings)
                } catch {
                    self.flutterResult?(FlutterError(code: "FILE_INIT_ERROR", message: "Could not create audio file.", details: error.localizedDescription))
                    return
                }
            }
            
            // 2. If buffer has data, write it.
            if pcmBuffer.frameLength > 0 {
                do {
                    try self.audioFile?.write(from: pcmBuffer)
                } catch {
                    self.flutterResult?(FlutterError(code: "FILE_WRITE_ERROR", message: "Could not write buffer to file.", details: error.localizedDescription))
                    return
                }
            }
            
            // 3. If buffer is empty, it's the end of the stream. Finalize and send the result.
            if pcmBuffer.frameLength == 0 {
                print("Finished writing all buffers. Sending path to Flutter.")
                self.flutterResult?(outputUrl.path)
                self.flutterResult = nil // Clear the stored result
                self.audioFile = nil // Release the file reference
            }
        }
    }
        
        
        
        func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
            print("Speech synthesizer finished its task.")
            self.speechSynthesizer = nil // Release the synthesizer
        }
        
        func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
            self.flutterResult?(FlutterError(code: "TTS_CANCELLED", message: "Speech synthesis was cancelled.", details: nil))
            self.flutterResult = nil
            self.audioFile = nil
            self.speechSynthesizer = nil
        }
}
