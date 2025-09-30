import Foundation
import SwiftUI
import OrderedCollections

struct FacebookView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController

    @State private var selectedProfile: UserProfile?

    private var columns: [GridItem] {
        return Array(repeating: GridItem(.flexible()), count: 3)
    }

    var body: some View {
        NavigationView {
            PageWrapper(
                toolbar: {
                    ToolBar(
                        title: NSLocalizedString("tab_facebook_feature", comment: ""),
                        imageName: "jess_joy_josie_kijken",
                        style: .titleLeftIconRight
                    )
                },
                content: {
                    if let profile = appState.userProfile, profile.isParent {
                        VStack {
                            ForEach(appState.userProfiles.values.filter { !$0.isInvisibleUser && appState.checkIsParent(userId: $0.id) }, id: \.id) { userProfile in
                                FacebookItem(
                                    firstname: userProfile.firstName,
                                    lastname: userProfile.lastName,
                                    age: "\(AppState.calculateAge(from: userProfile.birthdate) ?? 0)",
                                    city: userProfile.city,
                                    hobbies: userProfile.hobbies,
                                    bio: userProfile.bio,
                                    avatar: userProfile.avatar,
                                    isParent: userProfile.isParent,
                                    children: userProfile.children
                                )
                                .onTapGesture {
                                    selectedProfile = userProfile
                                }
                                .accessibilityIdentifier("\(userProfile.firstName) \(userProfile.lastName)")

                            }
                        }
                    } else {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(appState.userProfiles.values.filter { !$0.isInvisibleUser && appState.checkIsParent(userId: $0.id) }, id: \.id) { userProfile in
                                FacebookItem(
                                    firstname: userProfile.firstName,
                                    lastname: userProfile.lastName,
                                    age: "\(AppState.calculateAge(from: userProfile.birthdate) ?? 0)",
                                    city: userProfile.city,
                                    hobbies: userProfile.hobbies,
                                    bio: userProfile.bio,
                                    avatar: userProfile.avatar,
                                    isParent: userProfile.isParent,
                                    children: userProfile.children
                                )
                                .onTapGesture {
                                    selectedProfile = userProfile
                                }
                                .accessibilityIdentifier("\(userProfile.firstName) \(userProfile.lastName)")

                            }
                        }
                    }
                }
            )
            .sheet(item: $selectedProfile) { profile in
                FriendProfileView(
                    firstname: profile.firstName,
                    lastname: profile.lastName,
                    age: "\(AppState.calculateAge(from: profile.birthdate) ?? 0)",
                    city: profile.city,
                    hobbies: profile.hobbies,
                    bio: profile.bio,
                    avatar: profile.avatar,
                    userProfile: profile,
                    selectedProfile: $selectedProfile
                )
            }
            .environmentObject(appState)
            .environmentObject(firebaseController)
        }
    }
}
