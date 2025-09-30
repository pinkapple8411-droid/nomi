import Foundation
import SwiftUI
import Combine
import OrderedCollections
import FirebaseDatabase

var reportProfileID: String = ""
var reportingProfileID: String = ""
var reportReason: String = ""

struct FriendProfileView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var channelController: ChannelController
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject var profileController: ProfileController
    @EnvironmentObject var editProfileController: EditProfileController

    @Environment(\.presentationMode) var presentationMode

    @State var blockController = BlockController()
    @State var reportController = ReportController()

    @State var isReported = false
    @State var isFavorite = false
    @State var isBlocked = false

    var firstname: String
    var lastname: String
    var age: String
    var city: String
    var hobbies: [String]
    var bio: String
    var avatar: String
    @State var userProfile: UserProfile
    @Binding var selectedProfile: UserProfile?

    @State private var showBottomMenu = false
    @State private var showReportSheet: UserProfile?
    @State private var animate = false

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: "\(firstname) \(lastname)",
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            selectedProfile = nil
                        } label: {
                            Image(systemName: "chevron.left")
                                .imageScale(.large)
                                .foregroundColor(Color.black)
                        }
                        .accessibilityIdentifier("CloseOtherProfileButton")
                    },
                    rightButton: {
                        Button(action: {
                            showBottomMenu.toggle()
                        }) {
                            Image(systemName: "ellipsis.circle")
                                .imageScale(.large)
                                .foregroundColor(Color.black)
                        }
                        .accessibilityIdentifier("friendProfileOptionMenu")
                        .actionSheet(isPresented: $showBottomMenu) {
                            ActionSheet(
                                title: Text(NSLocalizedString("perform_action_text", comment: "")),
                                buttons: [
                                    .default(Text(NSLocalizedString("report_text", comment: ""))) {
                                        showReportSheet = userProfile
                                        showBottomMenu = false
                                    },
                                    .default(
                                        Text(
                                            isBlocked ?
                                            NSLocalizedString("community_user_unblock_button", comment: "") : NSLocalizedString("community_user_block_button", comment: ""))

                                    ) {

                                        if isBlocked {
                                            blockController.unBlockUserProfile(profileUserID: userProfile.id, userId: appState.user!.uid, blocks: appState.hasBlocked)
                                        } else {
                                            blockController.blockUserProfile(blockedUser: userProfile.id, userId: appState.user!.uid)
                                        }
                                        isBlocked = !isBlocked
                                        showBottomMenu = false
                                    },
                                    .cancel {
                                        showBottomMenu = false
                                    }
                                ]
                            )
                        }
                    }
                )
                .padding(.top, 40)
            },
            content: {
                VStack {
                    VStack(alignment: .leading) {
                        HStack {
                            CustomImage(imageResource: avatar)
                                .frame(width: 96, height: 96)
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Image(systemName: "calendar")
                                        .aspectRatio(contentMode: .fit)

                                    Text("\(age) jaar oud")
                                }
                                HStack {
                                    Image(systemName: "mappin.and.ellipse")
                                        .aspectRatio(contentMode: .fit)

                                    Text(city)
                                }
                            }
                            Spacer()
                        }
                    }
                    .padding(.bottom, 16)

                    if isBlocked {
                        Text(String(format: NSLocalizedString("chat_view_has_blocked", comment: ""), firstname))
                            .foregroundColor(Color.gray)
                            .accessibilityIdentifier("Blocked \(firstname)")
                    }

                    VStack(alignment: .leading, spacing: 20) {
                        if userProfile.isParent {
                            Divider()
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Image(systemName: "figure.and.child.holdinghands")
                                    Text(NSLocalizedString("my_children", comment: ""))
                                }
                                if userProfile.children.count > 0 {
                                    ForEach(userProfile.children, id: \.self) { child in
                                        Text(child).font(.defaultText)
                                    }
                                } else {
                                    Text(NSLocalizedString("children_not_known", comment: ""))
                                        .font(.defaultText)
                                        .foregroundColor(Color.gray)

                                }
                            }
                        }
                        Divider()
                        VStack(alignment: .leading, spacing: 5) {
                            Text(NSLocalizedString("profile_info_bio", comment: ""))
                                .font(.subTitle)
                            Text(bio)
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 5) {
                            Text(NSLocalizedString("profile_info_hobbies", comment: ""))
                                .font(.subTitle)
                            Text(String(hobbies.joined(separator: " ")))
                        }
                    }

                    Spacer()

                    HStack(spacing: 10) {
                        let favoritesLock = NSLock()
                        var debounceTimer: Timer?

                        if userProfile.canPrivateChat && !isBlocked {
                            CustomButton(
                                NSLocalizedString("Chat met \(firstname)", comment: ""),
                                action: {
                                    navigationManager.currentChannelId = nil
                                    navigationManager.currentChannelType = nil
                                    if !appState.channelExists(forUserId: userProfile.id) {
                                        chatController.createChannel(userProfile)
                                    }

                                    navigationManager.currentMainView = .chats
                                    navigationManager.currentChannelType = .privateChat
                                    navigationManager.currentChannelId = appState.getChannel(forUserId: userProfile.id)?.id
                                    selectedProfile = nil

                                    presentationMode.wrappedValue.dismiss()
                                },
                                image: Image(systemName: "bubble.fill")
                            )

                            Button(action: {
                                debounceTimer?.invalidate()

                                debounceTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { _ in
                                    favoritesLock.lock()
                                    defer { favoritesLock.unlock() }

                                    var favorites = appState.userProfile!.favorites

                                    if let index = favorites.firstIndex(of: userProfile.id), isFavorite {
                                        favorites.remove(at: index)
                                        isFavorite = false
                                    } else {
                                        favorites.append(userProfile.id)
                                        isFavorite = true
                                    }

                                    editProfileController.updateFavorites(favorites: favorites)
                                }
                            }) {
                                Image(systemName: isFavorite ? "star.fill" : "star")
                                    .font(.system(size: 18))
                            }
                            .frame(width: 50, height: 50)
                            .background(Color("brickOrange").opacity(0.35))
                            .foregroundColor(Color("golden"))
                            .cornerRadius(12)
                            .accessibilityIdentifier("MakeFavoriteButton")
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
        )
        .onAppear {
            var reportedUser = appState.getIsReported(userId: userProfile.id)
            reportProfileID = userProfile.id
            reportingProfileID = appState.user!.uid

            usleep(useconds_t(2 * 200))

            isReported = false
            if reportedUser != nil && TimeInterval(reportedUser!.timestamp) > (Date().timeIntervalSince1970 - (3600*24)) {
                isReported = true
            }

            isFavorite = false
            if (appState.userProfile?.favorites.firstIndex(of: userProfile.id)) != nil {
                isFavorite = true
            }

            isBlocked = appState.hasBlocked[userProfile.id] != nil
        }
        .sheet(item: $showReportSheet) { profile in
            ReportUserView(
                reportProfileID: profile.id,
                reportingProfileID: (appState.userProfile?.id ?? ""),
                isReporting: $showReportSheet
            )
        }
    }
}
