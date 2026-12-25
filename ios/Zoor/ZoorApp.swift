import AVFoundation
import SwiftUI

@main
struct ZoorApp: App {
    init() {
        // Timer beeps and the spoken cue play even with the ring switch on silent,
        // and mix over music instead of stopping it.
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    var body: some Scene {
        WindowGroup {
            WebShell()
                .ignoresSafeArea()
                .background(Color.black)
        }
    }
}
