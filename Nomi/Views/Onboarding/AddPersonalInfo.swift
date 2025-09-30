import SwiftUI

struct AddPersonalInfoView: View {

    @EnvironmentObject var onboardingController: OnboardingController
    @EnvironmentObject var appState: AppState

    @State var selectedImageToCrop: UIImage = UIImage()
    @State var selectedImage: UIImage = UIImage(named: "default_avatar")!
    @State var selectedImageName: String = "default_avatar"

    @State private var openCamera: Bool = false
    @State private var changeProfileImage: Bool = false
    @State private var showImageCropper: Bool = false

    @State private var isImage = false
    @State private var toggleImageSelection: Bool = false
    @State private var showHobbySelector: Bool = false

    @State private var hobbie: String = ""
    @State private var child: String = ""

    @State private var showAvatarPicker: Bool = false
    @State private var selectedAvatar: UIImage = UIImage()
    @State private var selectedAvatarName: String = ""

    var imagePickerDelegate: ImagePickerDelegate = FirebaseUploadDefaultProfileImage()
    var id: String

    let columns = [
        GridItem(.adaptive(minimum: 100))
    ]

    var body: some View {
        VStack(alignment: .center) {
            ZStack(alignment: .bottomTrailing) {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .clipShape(Circle())

                Image(systemName: "plus")
                    .frame(width: 32, height: 32)
                    .foregroundColor(Color.white)
                    .background(Circle().fill(Color("peacockBlue")))
                    .overlay(Circle().stroke(Color.white, lineWidth: 3))
            }
            .onTapGesture {
                toggleImageSelection.toggle()
            }
            .actionSheet(isPresented: $toggleImageSelection) {
                ActionSheet(
                    title: Text(NSLocalizedString("what_do_you_want_to_do", comment: "")),
                    buttons: [
                        .default(Text(NSLocalizedString("choose_profile_picture", comment: ""))) {
                            changeProfileImage = true
                            isImage = true
                            toggleImageSelection = false
                        },
                        .default(Text(NSLocalizedString("choose_avatar", comment: ""))) {
                            changeProfileImage = false
                            isImage = true
                            toggleImageSelection = false
                            showAvatarPicker = true
                        },
                        .default(Text(NSLocalizedString("make_profile_picture", comment: ""))) {
                            openCamera = true
                            isImage = true
                            toggleImageSelection = false
                        },
                        .default(Text(NSLocalizedString("no_profile_picture", comment: ""))) {
                            selectedImage = UIImage(named: "default_avatar")!
                            isImage = false
                            toggleImageSelection = false
                        },
                        .cancel {
                            toggleImageSelection = false
                        }
                    ]
                )
            }

            HStack {
                Text("\(onboardingController.firstName) \(onboardingController.lastName)")
                    .foregroundColor(Color.black)
                    .font(.largeTitle)
            }

            VStack(alignment: .leading) {
                HStack {
                    Image(systemName: "figure.and.child.holdinghands")
                    Text(NSLocalizedString("my_children", comment: ""))
                        .font(.defaultText)
                }
                HStack {
                    ZStack(alignment: .trailing) {
                        TextInput(text: $child, placeHolderText: "Vul je de naam van je kind in!")
                            .accessibilityIdentifier("profileChildInput")
                        Button(action: {
                            if !child.isEmpty {
                                onboardingController.selectChild(child: child)
                                child = ""
                            }
                        }) {
                            Image(systemName: "plus")
                                .font(.subheadline)
                                .foregroundColor(Color.white)
                                .frame(width: 30, height: 30)
                        }
                        .background(child.isEmpty ? Color.gray : Color("peacockBlue"))
                        .frame(width: 30, height: 30)
                        .cornerRadius(100)
                        .offset(x: -10)
                        .disabled(child.isEmpty)
                     }
                }
                LazyVGrid(columns: columns) {
                    ForEach($onboardingController.selectedChildren, id: \.self) { $child in
                        Button(action: {
                            onboardingController.selectChild(child: child)
                        }) {
                            HStack {
                                Text(child)
                                    .font(.subheadline)
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                Image(systemName: "multiply")
                            }
                            .padding(10)
                            .background(Color("nomi_appbar"))
                            .cornerRadius(8)
                        }
                        .foregroundColor(Color.black)
                    }
                }
                .padding()
            }
            .padding(.vertical, 10)

            VStack(alignment: .leading, spacing: 10) {
                Text(NSLocalizedString("profile_info_bio", comment: ""))
                    .foregroundColor(Color.black)
                    .font(.subTitle)
                TextEditor(text: $onboardingController.bio)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(.white, opacity: 0.7, strokeWidth: 0.3, strokeColor: .gray)
                    )
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 85, maxHeight: 150)
            }

            VStack {
                HStack {
                    ZStack(alignment: .trailing) {
                        TextInput(text: $hobbie, placeHolderText: "Hobby")

                        Button(action: {
                            if !hobbie.isEmpty {
                                onboardingController.selectHobby(hobby: hobbie)
                                hobbie = ""
                            }
                        }) {
                            Image(systemName: "plus")
                                .font(.subheadline)
                                .foregroundColor(Color.white)
                                .frame(width: 30, height: 30)
                        }
                        .background(hobbie.isEmpty ? Color.gray : Color("peacockBlue"))
                        .frame(width: 30, height: 30)
                        .cornerRadius(100)
                        .offset(x: -10)
                        .disabled(hobbie.isEmpty)
                    }

                    Button(action: {
                        showHobbySelector = true
                    }) {
                        Image(systemName: "list.bullet")
                            .foregroundColor(Color.white)
                            .padding(10)
                            .font(.largeTitle)
                            .frame(width: 50, height: 50)
                    }
                    .background(Color("peacockBlue"))
                    .cornerRadius(12)
                    .frame(width: 50, height: 50)
                }
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach($onboardingController.selectedHobbies, id: \.self) { $hobby in
                        Button(action: {
                            onboardingController.selectHobby(hobby: hobby)
                        }) {
                            HStack {
                                Text(hobby)
                                    .font(.subheadline)
                                Image(systemName: "multiply")
                            }
                            .padding(10)
                            .background(Color("nomi_appbar"))
                            .cornerRadius(8)
                        }
                        .foregroundColor(Color.black)
                    }
                }
                .padding(.vertical, 10)
            }
            .padding(.vertical, 10)

            Spacer()

            CustomButton(NSLocalizedString("next", comment: ""), action: {
                if isImage == false {
                    let imageData = selectedImage.cgImage?.dataProvider?.data as Data?

                    if let data = imageData {
                        imagePickerDelegate.pickedImage(
                            imageData: data,
                            id: id,
                            imageName: selectedImageName)
                    } else {
                        imagePickerDelegate.pickedImage(
                            imageData: UIImage(named: "default_avatar")?.pngData(),
                            id: id,
                            imageName: selectedImageName)
                    }
                }
                onboardingController.saveHobbies()
                onboardingController.savePersonalInfo()
                onboardingController.saveChildren()
                hobbie = ""
                child = ""

                appState.userProfile?.next()
                appState.firebaseController!.updateUserProfile()
            }).disabled(onboardingController.disabled)
        }
        .frame(maxHeight: .infinity)
        .sheet(isPresented: $openCamera) {
            ImagePicker(
                selectedImage: $selectedImage,
                changeProfileImage: $openCamera,
                showImageCropper: $showImageCropper,
                sourceType: .camera)
        }
        .sheet(isPresented: $changeProfileImage) {
            ImagePicker(
                selectedImage: $selectedImage,
                changeProfileImage: $changeProfileImage,
                showImageCropper: $showImageCropper,
                sourceType: .photoLibrary)
        }
        .sheet(isPresented: $showAvatarPicker) {
            AvatarPicker(
                isOpen: $showAvatarPicker,
                selected: $selectedAvatar,
                selectedName: $selectedAvatarName,
                action: {
                    selectedImage = UIImage(named: selectedAvatarName)!
                }
            )
        }
        .sheet(isPresented: $showImageCropper) {
            ImageCropper(
                imageToCrop: $selectedImage,
                selectedImage: $selectedImage,
                visible: $showImageCropper,
                id: id,
                delegateHandler: FirebaseUploadProfileImage()
            )
        }
        .sheet(isPresented: $showHobbySelector) {
            HobbyPicker(
                showHobbySelector: $showHobbySelector,
                selectHobby: onboardingController.selectHobby,
                selectedHobbies: $onboardingController.selectedHobbies,
                handleSave: {
                    onboardingController.saveHobbies()
                }
            )
        }
    }
}
