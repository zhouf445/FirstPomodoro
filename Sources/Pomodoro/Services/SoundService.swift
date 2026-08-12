import AppKit

class SoundService {
    static let shared = SoundService()

    func playComplete() {
        NSSound.beep()
    }
}
