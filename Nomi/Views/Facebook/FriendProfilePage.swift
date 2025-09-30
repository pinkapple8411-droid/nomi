//
//  FriendProfileView.swift
//  Nomi
//
//  Created by emy veerman on 08/12/2022.
//

import Foundation
import SwiftUI

struct FriendProfileView: View {
    @Namespace private var animation

    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var navigationManager: NavigationManager
    @StateObject var chatController = ChatController()

    @StateObject var profileController = ProfileController()
    @ObservedObject private var channelController = ChannelController.shared

    @State var isActiveChatView = false

    @State private var startChat = false
    @State private var createChat = false

    var firstname: String
    var lastname: String
    var age: String
    var city: String
    var hobbies: [String]
    var bio: String
    var avatar: String
    var userProfile: UserProfile

    var body: some View {

            Background {
                NavigationLink(isActive: $profileController.openEditProfileView) {
                    EditProfileView()
                        .environmentObject(profileController)
                } label: {
                    EmptyView()
                }.hidden()

                VStack {
                    HStack {
                        NomiImage(imageResource: avatar)
                            .scaledToFit()
                            .frame(width: 128, height: 128)
                            .clipShape(Circle())
                            .matchedGeometryEffect(id: "ProfileImage", in: animation)

                        VStack(alignment: .leading) {
                            // Name
                            HStack {
                                Image(systemName: "person")
                                    .aspectRatio(contentMode: .fit)

                                Text("\(firstname) \(lastname)")
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            // Age
                            HStack {
                                Image(systemName: "calendar")
                                    .aspectRatio(contentMode: .fit)

                                Text("\(age)")

//                                Text(NSLocalizedString("age", comment: ""))
                            }

                            // City
                            HStack {
                                Image(systemName: "map")
                                    .aspectRatio(contentMode: .fit)

                                Text(city)
                            }
                        }

                        Spacer()
                    }

                    // MARK: Message Friend
                    if let chatChannel = channelController.getUserChannel(forUserId: userProfile.id) {

                        Divider()

                        // FIXME: Use this horizontal action bar for future feature actions
                        HStack(spacing: 0) {
                            NavigationLink(destination:
                                ChatView(channel: Channel(chatChannel: chatChannel)), isActive: $startChat
                            ) {
                                EmptyView()
                            }
                            .foregroundColor(Color.black)

                            Button(action: {
                                startChat = true
                            }) {
                                Text(NSLocalizedString("community_user_chat_button", comment: ""))
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 8)
                                    .background(Color("nomi_appbar_active_capsule"))
                                    .clipShape(Capsule())
                            }
                            .foregroundColor(Color.black)
                            .padding(.vertical, 8)

                            Spacer()
                        }
                    } else {
                        Divider()

                        HStack(spacing: 0) {
                            Button(action: {
                                createChat = true
                            }) {
                                Text(NSLocalizedString("community_user_chat_button", comment: ""))
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 8)
                                    .background(Color("nomi_appbar_active_capsule"))
                                    .clipShape(Capsule())
                            }
                            .foregroundColor(Color.black)

                            Spacer()
                        }
                    }

                    Divider()

                    HStack {
                        VStack(alignment: .leading, spacing: 0) {
                            // Hobbies
                            Text(NSLocalizedString("profile_info_hobbies", comment: ""))
                                .fontWeight(.bold)

                            ScrollView {
                                Text(String(hobbies.joined(separator: " ")))
                            }
                            .frame(height: 128)
                            .padding(.bottom, 8)

                            Divider()

                            // Bio
                            Text(NSLocalizedString("profile_info_bio", comment: ""))
                                .fontWeight(.bold)
                                .padding(.top, 8)

                            ScrollView {
                                Text(bio)
                            }
                            .frame(height: 128)
                            .padding(.bottom, 8)
                        }
                    }
                    Spacer()
                }
            }
            .padding()
            .onAppear {
                profileController.appState = appState
                chatController.firebaseController = firebaseController
                profileController.firebaseController = firebaseController
                profileController.configure()
            }
            .navigationViewStyle(.stack)
            .navigationBarTitle(NSLocalizedString("community_about_user", comment: ""), displayMode: .inline)
            .environmentObject(chatController)
            .alert(isPresented: $createChat) {
                Alert(
                    title: Text("\(NSLocalizedString("create_chat_view_start_chat_with", comment: "")) \(firstname) \(lastname)"),
                    primaryButton: .default(Text(NSLocalizedString("create_chat_view_yes", comment: ""))) {
                        firebaseController.createChannel(withUserId: userProfile.id) { result in
                            print(result)
                            switch result {
                            case .failure(let error):

                                print(error.localizedDescription)
                            case .success(let channel):
                                startChat = true
                            }
                        }
                    },
                    secondaryButton: .cancel(Text(NSLocalizedString("create_chat_view_no", comment: "")))
                )
            }
    }
}
