import SwiftUI

struct EditProfileView: View {

    @EnvironmentObject var profileController: ProfileController
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var editProfileController: EditProfileController

    @ObservedObject var viewModel: UserViewModel
    @Binding var showEditProfileSheet: Bool

    @State var firstName: String = ""
    @State var lastName: String = ""
    @State var age: String = ""
    @State private var bio: String = ""

    @State private var showHobbySelector: Bool = false
    @State private var hobbie: String = ""
    @State private var selectedHobbies: [String] = []
    @State private var child: String = ""
    @State private var children: [String] = []

    @FocusState private var isBioFocused: Bool

    let columns = [
        GridItem(.adaptive(minimum: 100))
    ]

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("Profiel bewerken", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            showEditProfileSheet = false
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(Color.black)
                        }
                        .accessibilityIdentifier("profileBackButton")
                    }
                )
                .padding(.top, 40)
            },
            content: {
                ZStack(alignment: .bottomTrailing) {
                    NomiPhotoPicker(
                        actionSheetTitle: NSLocalizedString("photo_picker_actionsheet_title_profile_picture", comment: ""),
                        imagePickPhotoDelegate: FirebaseUploadProfileImage(),
                        imagePickAvatarDelegate: FirebaseUploadDefaultProfileImage(),
                        id: FirebaseUserService.shared.getUid(),
                        imageUrl: viewModel.user?.avatar ?? "default_avatar"
                    )
                    .clipShape(Circle())

                    Image(systemName: "camera.fill")
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(Color.white)
                        .background(Circle().fill(Color("peacockBlue")))
                        .overlay(Circle().stroke(Color.white, lineWidth: 3))
                }
                if let user = appState.userProfile, user.isParent {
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
                                        selectChild(child: child)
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
                                .accessibilityIdentifier("profileChildButton")
                            }
                        }
                        LazyVGrid(columns: columns) {
                            ForEach($children, id: \.self) { $child in
                                Button(action: {
                                    selectChild(child: child)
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
                        .accessibilityIdentifier("profileHobbies")
                    }
                    .padding(.vertical, 10)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(NSLocalizedString("profile_info_bio", comment: ""))
                        .foregroundColor(Color.black)
                        .font(.subTitle)
                    TextEditor(text: $bio)
                        .focused($isBioFocused)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(.white.opacity(0.7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7)
                                        .stroke(Color.gray, lineWidth: 0.3)
                                )
                        )
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .frame(minHeight: 85, maxHeight: 150)
                        .accessibilityIdentifier("profileBio")
                }

                VStack {
                    HStack {
                        ZStack(alignment: .trailing) {
                            TextInput(text: $hobbie, placeHolderText: "Hobby")
                                .accessibilityIdentifier("profileHobbyInput")
                            Button(action: {
                                if !hobbie.isEmpty {
                                    selectHobby(hobby: hobbie)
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
                            .accessibilityIdentifier("profileHobbyButton")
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
                        .accessibilityIdentifier("profileHobbyMoreButton")
                    }
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach($selectedHobbies, id: \.self) { $hobby in
                            if hobby != "" {
                                Button(action: {
                                    selectHobby(hobby: hobby)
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
                    }
                    .accessibilityIdentifier("profileHobbies")
                    .padding(.vertical, 10)
                }
                .padding(.vertical, 10)

                Spacer()
            }
        )
        .onAppear {
            bio = viewModel.user?.bio ?? ""
            selectedHobbies = viewModel.user?.hobbies ?? []
            children = viewModel.user?.children ?? []
        }
        .onChange(of: selectedHobbies) { newValue in
            editProfileController.updateHobbies(newHobbies: newValue)
        }
        .onChange(of: children) { newValue in
            editProfileController.updateChildren(newChildren: newValue)
        }
        .onChange(of: isBioFocused) { focused in
            if !focused {
                editProfileController.updateBio(newBio: bio)
            }
        }
        .sheet(isPresented: $showHobbySelector) {
            HobbyPicker(
                showHobbySelector: $showHobbySelector,
                selectHobby: selectHobby,
                selectedHobbies: $selectedHobbies
            )
        }
    }

    private func selectHobby(hobby: String) {
        DispatchQueue.main.async {
            if let index = selectedHobbies.firstIndex(of: hobby) {
                selectedHobbies.remove(at: index)
            } else {
                selectedHobbies.append(hobby)
            }
        }
    }

    private func selectChild(child: String) {
        DispatchQueue.main.async {
            if let index = children.firstIndex(of: child) {
                children.remove(at: index)
            } else {
                children.append(child)
            }
        }
    }
}
