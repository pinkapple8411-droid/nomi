import SwiftUI
import Combine
import Foundation

struct NetworkImage: View {
    @StateObject private var viewModel = ViewModel()
    @State var networkURL: String
    var processedURL: String? {
        if let videoID = extractYouTubeVideoID(from: networkURL) {
            return "https://img.youtube.com/vi/\(videoID)/hqdefault.jpg"
        }
        return networkURL
    }

    var body: some View {
        Group {
            if let data = viewModel.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if viewModel.isLoading {
                ProgressView()
            } else {
                Image(systemName: "photo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundColor(Color("nomi_appbar_text"))
            }
        }
        .onAppear {
            if let imageURL = processedURL {
                viewModel.loadImage(from: URL(string: imageURL))
            }
        }
        .onChange(of: self.networkURL) { _ in
            if let newImageURL = processedURL {
                withAnimation(.easeInOut(duration: 1.0)) {
                    viewModel.loadImage(from: URL(string: newImageURL))
                }
            }
        }
    }
}

func extractYouTubeVideoID(from url: String) -> String? {
    let pattern = #"(?:(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/))([^"&?/ ]{11})"#

    if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
       let match = regex.firstMatch(in: url, options: [], range: NSRange(location: 0, length: url.utf16.count)) {
        if let range = Range(match.range(at: 1), in: url) {
            return String(url[range])
        }
    }
    return nil
}
