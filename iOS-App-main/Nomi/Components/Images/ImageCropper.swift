import Foundation
import SwiftUI
import UIKit
import CropViewController
import SDWebImageWebPCoder

extension UIImage {
    func scalePreservingAspectRatio(targetSize: CGSize) -> UIImage {
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height

        let scaleFactor = min(widthRatio, heightRatio)

        let scaledImageSize = CGSize(
            width: targetSize.width,
            height: targetSize.height
        )

        let renderer = UIGraphicsImageRenderer(size: scaledImageSize)

        let scaledImage = renderer.image { _ in
            self.draw(in: CGRect(
                origin: .zero,
                size: scaledImageSize
            ))
        }

        return scaledImage
    }
}

struct ImageCropper: UIViewControllerRepresentable {
    @Binding var imageToCrop: UIImage
    @Binding var selectedImage: UIImage
    @Binding var visible: Bool

    var id: String
    var delegateHandler: ImagePickerDelegate
    var onImageUploaded: ((String) -> Void)?

    class Coordinator: NSObject, CropViewControllerDelegate {
        let parent: ImageCropper

        var imagePickerDelegate: ImagePickerDelegate!

        init(_ parent: ImageCropper) {
            self.parent = parent

            self.imagePickerDelegate = parent.delegateHandler
        }

        func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {

            let imageName = "profile_image_\(Date().timeIntervalSince1970)"

            let webpData = SDImageWebPCoder.shared.encodedData(
                with: image,
                format: .webP,
                options: [.encodeMaxFileSize: 1024 * 100, .encodeMaxPixelSize: CGSize(width: 200, height: 200)]
            )

            let callback = parent.onImageUploaded

            if let customDelegate = imagePickerDelegate as? ImagePickerWithCallback {
                customDelegate.pickedImage(
                    imageData: webpData,
                    id: parent.id,
                    imageName: imageName,
                    completion: { imageUrl in
                        callback?(imageUrl)
                    }
                )
            } else {
                imagePickerDelegate?.pickedImage(
                    imageData: webpData,
                    id: parent.id,
                    imageName: imageName)
            }

            parent.selectedImage = image

            withAnimation {
                parent.visible = false
            }
        }

        func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
            withAnimation {
                parent.visible = false
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }

    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {}

    func makeUIViewController(context: Context) -> some UIViewController {
        let img = self.imageToCrop
        let cropViewController = CropViewController(image: img)
        cropViewController.aspectRatioPreset = .presetSquare
        cropViewController.aspectRatioLockEnabled = true
        cropViewController.aspectRatioPickerButtonHidden = true
        cropViewController.resetAspectRatioEnabled = false

        cropViewController.delegate = context.coordinator
        return cropViewController
    }
}
