import Foundation
import SwiftUI
import Firebase

struct GroupPhotoPicker: View {

    var actionSheetTitle: String = NSLocalizedString("photo_picker_actionsheet_title_profile_picture", comment: "")

    @State var changeProfileImage = false

    @State var openOptions = false
    @State var openCameraRoll = false
    @State var openPhotoPicker = false

    @State var openNomiPicker = false

    @State var cropImage = false

    @State var hasCameraSupport = false

    @State var imageSelected: UIImage = UIImage()
    @State var imageName: String = "default_avatar"

    @State private var showImageCropper = false
    @State private var tempInputImage: UIImage = UIImage()

    @State var showNomis = false

    var imagePickPhotoDelegate: ImagePickerDelegate
    var imagePickAvatarDelegate: ImagePickerDelegate
    var id: String

    @State var imageUrl: String?

    @State var selectedImage: String?

    var body: some View {
        Button {
            openOptions = true
            hasCameraSupport = UIImagePickerController.isSourceTypeAvailable(.camera)
            openPhotoPicker = !hasCameraSupport

            if openPhotoPicker {
                changeProfileImage = true
            }

        } label: {
            ZStack(alignment: .bottomTrailing) {
                GroupImage(groupId: self.id)
                Image(systemName: "camera.fill")
                    .frame(width: 40, height: 40)
                    .foregroundColor(Color.white)
                    .background(Circle().fill(Color("peacockBlue")))
                    .overlay(Circle().stroke(Color.white, lineWidth: 3))
            }
            .actionSheet(isPresented: $hasCameraSupport) {
                ActionSheet(
                    title: Text(self.actionSheetTitle),
                    buttons: ([
                        .default(Text(NSLocalizedString("photo_picker_actionsheet_open_nomi_select", comment: ""))) {
                            openNomiPicker = true
                        },
                        .default(Text(NSLocalizedString("photo_picker_actionsheet_take_photo", comment: ""))) {
                            openCameraRoll = true
                            changeProfileImage = true
                        },
                        .default(Text(NSLocalizedString("photo_picker_actionsheet_open_library", comment: ""))) {
                            openPhotoPicker = true
                            changeProfileImage = true
                        },
                        .cancel {
                            changeProfileImage = false
                        }
                    ])
                )
            }.sheet(isPresented: $openNomiPicker) {
                AvatarPicker(
                    isOpen: $openNomiPicker,
                    selected: $imageSelected,
                    selectedName: $imageName,
                    action: {
                        changeProfileImage = changeProfileImage
                        imagePickAvatarDelegate.pickedImage(
                            imageData: imageSelected.pngData(),
                            id: id,
                            imageName: imageName
                        )
                    }
                )
            }.sheet(isPresented: $openCameraRoll) {
                ImagePicker(
                    selectedImage: $imageSelected,
                    changeProfileImage: $changeProfileImage,
                    showImageCropper: $showImageCropper,
                    sourceType: .camera
                )
            }.sheet(isPresented: $openPhotoPicker) {
                ImagePicker(
                    selectedImage: $imageSelected,
                    changeProfileImage: $changeProfileImage,
                    showImageCropper: $showImageCropper,
                    sourceType: .photoLibrary
                )
            }
            .sheet(isPresented: $showImageCropper) {
                ImageCropper(
                    imageToCrop: $imageSelected,
                    selectedImage: $imageSelected,
                    visible: self.$showImageCropper,
                    id: id,
                    delegateHandler: self.imagePickPhotoDelegate
                )
            }
        }
    }
}
