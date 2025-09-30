import Foundation
import SwiftUI
import Firebase

struct NomiPhotoPicker: View {

    var actionSheetTitle: String = NSLocalizedString("photo_picker_actionsheet_title_profile_picture", comment: "")

    @State var changeProfileImage = false

    @State var openOptions = false
    @State var openCameraRoll = false
    @State var openPhotoPicker = false

    @State var openNomiPicker = false

    @State var cropImage = false

    @State var hasCameraSupport = false

    @State var imageSelected: UIImage = UIImage()
    @State var selectedAvatar: UIImage = UIImage()
    @State var selectedAvatarName: String = "default_avatar"

    @State private var showImageCropper = false
    @State private var tempInputImage: UIImage = UIImage()

    @State var showNomis = false

    var imagePickPhotoDelegate: ImagePickerDelegate
    var imagePickAvatarDelegate: ImagePickerDelegate
    var id: String

    @State private var reloadID = UUID()
    @State var imageUrl: String

    var body: some View {
        Button(action: {
            openOptions = true
            hasCameraSupport = UIImagePickerController.isSourceTypeAvailable(.camera)
            openPhotoPicker = !hasCameraSupport

            if openPhotoPicker {
                changeProfileImage = true
            }

        }, label: {
            ZStack(alignment: .bottomTrailing) {
                CustomImage(imageResource: imageUrl)
                    .id(reloadID)
                    .frame(width: 128, height: 128)

                Image(systemName: "plus")
                    .frame(width: 32, height: 32)
                    .foregroundColor(Color("nomi_appbar_active_capsule"))
                    .background(Color("nomi_appbar_text_active"))
                    .clipShape(Circle())
            }
        })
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
                selected: $selectedAvatar,
                selectedName: $selectedAvatarName,
                action: {
                    changeProfileImage = true
                    imageUrl = selectedAvatarName
                    reloadID = UUID()
                    imagePickAvatarDelegate.pickedImage(
                        imageData: selectedAvatar.pngData(),
                        id: id,
                        imageName: selectedAvatarName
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
                delegateHandler: self.imagePickPhotoDelegate,
                onImageUploaded: { newImageUrl in
                  imageUrl = newImageUrl
                  reloadID = UUID()
                }
            )
        }
        .onChange(of: imageUrl) { newValue in
            print("Nieuw plaatje: \(newValue)")
        }
    }
}
