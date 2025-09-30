import SwiftUI
import Firebase
import FirebaseDatabase
import AVKit
import UIKit
import youtube_ios_player_helper
import Gifu

struct GifView: UIViewRepresentable {
    let gifName: String

    func makeUIView(context: Context) -> GifImageView {
        let gifImageView = GifImageView()
        gifImageView.startAnimatingGif(gifName)
        return gifImageView
    }

    func updateUIView(_ uiView: GifImageView, context: Context) {
        // De animatie wordt beheerd door de GifImageView zelf.
    }
}
