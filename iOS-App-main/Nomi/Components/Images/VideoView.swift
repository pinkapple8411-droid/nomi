import Foundation
import WebKit
import SwiftUI

struct VideoView: UIViewRepresentable {

    let videoId: String

    func makeUIView(context: Context) -> WKWebView {
        return WKWebView()
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        guard let youtubeUrl = URL(string: "https://youtube.com/embed/\(videoId)") else {return}
        uiView.scrollView.isScrollEnabled = false
        uiView.load(URLRequest(url: youtubeUrl))

        if videoId == "" {
            uiView.isHidden = true
        } else {
            uiView.isHidden = false
        }

    }

}
