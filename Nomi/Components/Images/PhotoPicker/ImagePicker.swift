import SwiftUI
import UIKit

import CropViewController

struct ImagePicker: UIViewControllerRepresentable {

    @Binding var selectedImage: UIImage
    @Binding var changeProfileImage: Bool
    @Binding var showImageCropper: Bool

    @Environment(\.presentationMode) private var presentationMode
    var sourceType: UIImagePickerController.SourceType = .photoLibrary

    func makeUIViewController(context: UIViewControllerRepresentableContext<ImagePicker>) -> some UIImagePickerController {
        let imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = false

        if !UIImagePickerController.isSourceTypeAvailable(.camera) {
            imagePicker.sourceType = .photoLibrary
            imagePicker.delegate = context.coordinator
            return imagePicker
        }

        imagePicker.sourceType = sourceType
        imagePicker.delegate = context.coordinator

        return imagePicker
    }

    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
        // leave alone fore right now
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate {
        var parent: ImagePicker

        private var image: UIImage?
        private var croppingStyle = CropViewCroppingStyle.default

        private var croppedRect = CGRect.zero
        private var croppedAngle = 0

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
            parent.showImageCropper = true
        }

        func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {

        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.changeProfileImage = false
            parent.presentationMode.wrappedValue.dismiss()
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
}
