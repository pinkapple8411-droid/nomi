import SwiftUI
import Firebase
import FirebaseDatabase
import AVKit
import UIKit
import youtube_ios_player_helper
import Gifu

class GifImageView: UIImageView, GIFAnimatable {
    public lazy var animator: Animator? = {
        return Animator(withDelegate: self)
    }()

    private var gifName: String?

    override public func display(_ layer: CALayer) {
        updateImageIfNeeded()
    }

    func startAnimatingGif(_ gifName: String) {
        self.gifName = gifName
        animate(withGIFNamed: gifName)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: delayGifAnimation)
    }

    @objc private func delayGifAnimation() {
        guard let gifName = gifName else { return }
        stopAnimatingGIF()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            self.animate(withGIFNamed: gifName)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: self.delayGifAnimation)
        }
    }
}
