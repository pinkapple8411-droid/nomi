import SwiftUI

struct FallbackImage: View {
    let url: URL
    @State private var uiImage: UIImage?

    var body: some View {
        Group {
            if let image = uiImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Text("Afbeelding laden...")
            }
        }
        .onAppear {
            loadImage(from: url)
        }
    }

    private func loadImage(from url: URL) {
        if let cachedImage = ImageCache.shared.image(forKey: url.absoluteString) {
            uiImage = cachedImage
        } else {
            DispatchQueue.global().async {
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        uiImage = image
                        ImageCache.shared.setImage(image, forKey: url.absoluteString)
                    }
                }
            }
        }
    }
}
