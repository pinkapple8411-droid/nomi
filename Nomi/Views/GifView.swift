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
