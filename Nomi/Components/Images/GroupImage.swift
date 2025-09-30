import Foundation
import SwiftUI

struct GroupImage: View {
    @State var source: String?

    @State private var isLoading: Bool = false

    @State private var image: Image?

    let groupId: String
    @StateObject private var vm = GroupDetailViewModel()

    // For network Image
    @StateObject private var viewModel = ViewModel()

    init(groupId: String) {
        self.groupId = groupId
    }

    var body: some View {
        VStack {
            if isLoading {
                ProgressView().frame(width: 96, height: 96)
            } else {
                image?
                    .resizable()
                    .frame(width: 96, height: 96)
                    .clipShape(Circle())
                    .scaledToFit()
            }
        }
        .onAppear {
            vm.listenToRealtimeDatabase(groupId: self.groupId)

            updateImage(self.source)
        }
        .onReceive(vm.$group) { newValue in
            self.source = newValue?.avatar

            updateImage(newValue?.avatar)
        }
        .onChange(of: vm.group?.avatar) { newValue in
            self.source = newValue

            updateImage(newValue)
        }
        .onDisappear {
            vm.stopListening()
        }
    }

    func updateImage(_ updatedValue: String?) {
        self.source = updatedValue

        if let imageSource = updatedValue,
           imageSource.verifyUrl(urlString: imageSource) {
            isLoading = true
            viewModel.loadImage(from: URL(string: imageSource)) {
                loadImage()
                isLoading = false
            }
        } else {
            loadImage()
        }
    }

    func loadImage() {
        guard let imageSource = self.source else { return }

        if imageSource == "" {
            guard let defaultImage = UIImage(named: "default_avatar") else { return }
            self.image = Image(uiImage: defaultImage)
        } else if imageSource.verifyUrl(urlString: imageSource) {
            if let data = viewModel.imageData,
               let uiImage = UIImage(data: data) {
                self.image = Image(uiImage: uiImage)
            } else if viewModel.isLoading {
                self.isLoading = true
            } else {
//                Image(systemName: "photo")
            }

        } else {
            guard let nomiImage = UIImage(named: imageSource) else { return }
            self.image = Image(uiImage: nomiImage)
        }
    }
}
