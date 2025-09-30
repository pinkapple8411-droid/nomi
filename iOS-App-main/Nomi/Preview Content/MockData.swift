////
////  MockData.swift
////  Nomi
////
////  Created by Joris Vos on 30/03/2022.
////
//
// import Foundation
// import OrderedCollections
//
// class MockData {
//    static let mockUserProfileJoris = UserProfile(id: "1", firstName: "Joris",
//                                                  lastName: "Vos",
//                                                  age: 22,
//                                                  city: "Wezep",
//                                                  bio: "Dit is mijn bio!",
//                                                  avatar: "commando_nomi",
//                                                  color: "badAssPink",
//                                                  hobbies: ["hockey", "gamen"],
//                                                  onboardingPhase: .completed)
//    static let mockUserProfileJanJaap = UserProfile(id: "2",
//                                                    firstName: "Jan-Jaap",
//                                                    lastName: "van Gool",
//                                                    age: 22,
//                                                    city: "Niet Wezep",
//                                                    bio: "Dit is zijn bio!",
//                                                    avatar: "astro_nomi",
//                                                    color: "brickOrange",
//                                                    hobbies: ["voetbal", "gamen"],
//                                                    onboardingPhase: .completed)
//    static let mockUserProfileChaoxin = UserProfile(id: "11",
//                                                 firstName: "Chaoxin",
//                                                 lastName: "Yang",
//                                                 age: 22,
//                                                 city: "Niet Wezep",
//                                                 bio: "Dit is zijn bio!",
//                                                 avatar: "eenhoorn_nomi",
//                                                 color: "brickOrange",
//                                                 hobbies: ["voetbal", "gamen"],
//                                                 onboardingPhase: .completed)
//    static let mockUserProfileThomas = UserProfile(id: "12",
//                                                   firstName: "Thomas",
//                                                   lastName: "Ponzo",
//                                                   age: 22,
//                                                   city: "Niet Wezep",
//                                                   bio: "Dit is zijn bio!",
//                                                   avatar: "frankenstein_nomi",
//                                                   color: "brickOrange",
//                                                   hobbies: ["voetbal", "gamen"],
//                                                   onboardingPhase: .completed)
//    static let mockUserProfiles: OrderedDictionary<String, UserProfile> = ["1": mockUserProfileJoris,
//                                                                           "2": mockUserProfileJanJaap,
//                                                                           "11": mockUserProfileChaoxin,
//                                                                           "12": mockUserProfileThomas]
//
//    static let mockChatMessageOne = Message(id: "3",
//                                            senderId: "1",
//                                            message: "Mijn naam is Joris!",
//                                            timestamp: Date().timeIntervalSince1970)
//    static let mockChatMessageTwo = Message(id: "4",
//                                            senderId: "2",
//                                            message: "Mijn naam is Jan-Jaap!",
//                                            timestamp: Date().timeIntervalSince1970)
//
//    static let mockChannelOne = Channel(id: "5",
//                                        users: ["1", "2"],
//                                        messages: [mockChatMessageOne, mockChatMessageTwo])
//    static let mockChannelTwo = Channel(id: "6",
//                                        users: ["1", "2"],
//                                        messages: [mockChatMessageOne, mockChatMessageTwo])
//    static let mockChannelThree = Channel(id: "7",
//                                          users: ["1", "2"],
//                                          messages: [mockChatMessageOne, mockChatMessageTwo])
//
////    static let mockGroupChannelOne = GroupChannel(id: "8",
////                                                  displayName: "Lego chat",
////                                                  description: "Een chat waar we het hebben over Lego",
////                                                  avatar: "astro_nomi",
////                                                  groupAdmin: "1",
////                                                  users: ["1", "2", "3"],
////                                                  messages: [mockChatMessageOne, mockChatMessageTwo],
////                                                  requests: ["1"])
////    static let mockGroupChannelTwo = GroupChannel(id: "9",
////                                                  displayName: "Dans chat",
////                                                  description: "Een chat waar we het hebben over Dansen",
////                                                  avatar: "eenhoorn_nomi",
////                                                  groupAdmin: "2",
////                                                  users: ["1", "2"],
////                                                  messages: [mockChatMessageOne, mockChatMessageTwo],
////                                                  requests: ["1", "2"])
////    static let mockGroupChannelThree = GroupChannel(id: "10",
////                                                    displayName: "Sport chat",
////                                                    description: "Een chat waar we het hebben over Sport",
////                                                    avatar: "commando_nomi",
////                                                    groupAdmin: "1",
////                                                    users: ["1", "2", "3", "4"],
////                                                    messages: [mockChatMessageOne, mockChatMessageTwo],
////                                                    requests: ["1", "2", "3"])
////    static let mockGroupChannelFour = GroupChannel(id: "13",
////                                                    displayName: "Joinable chat",
////                                                    description: "Een chat die gejoined kan worden",
////                                                    avatar: "commando_nomi",
////                                                    groupAdmin: "4",
////                                                    users: ["4"],
////                                                    messages: [mockChatMessageOne, mockChatMessageTwo],
////                                                    requests: ["1", "2", "3"])
//
//    static var mockAppState: AppState {
//        let appState = AppState()
//        appState.userProfiles = MockData.mockUserProfiles
//        appState.userProfile = MockData.mockUserProfileJoris
//        appState.channels = ["5": MockData.mockChannelOne, "6": MockData.mockChannelTwo, "7": MockData.mockChannelThree]
//        appState.groupChannels = ["8": MockData.mockGroupChannelOne,
//                                  "9": MockData.mockGroupChannelTwo,
//                                  "10": MockData.mockGroupChannelThree]
//        appState.groupChannelsInfo = ["8": MockData.mockGroupChannelOne,
//                                      "9": MockData.mockGroupChannelTwo,
//                                      "10": MockData.mockGroupChannelThree,
//                                      "13": MockData.mockGroupChannelFour]
//        appState.invites = ["13"]
//        return appState
//    }
//    static var mockJanJaapAppState: AppState {
//        let appState = AppState()
//        appState.userProfiles = MockData.mockUserProfiles
//        appState.userProfile = MockData.mockUserProfileJanJaap
//        appState.channels = ["5": MockData.mockChannelOne, "6": MockData.mockChannelTwo, "7": MockData.mockChannelThree]
//        appState.groupChannels = ["8": MockData.mockGroupChannelOne,
//                                  "9": MockData.mockGroupChannelTwo,
//                                  "10": MockData.mockGroupChannelThree]
//        appState.groupChannelsInfo = ["8": MockData.mockGroupChannelOne,
//                                      "9": MockData.mockGroupChannelTwo,
//                                      "10": MockData.mockGroupChannelThree,
//                                      "13": MockData.mockGroupChannelFour]
//        appState.invites = ["13"]
//        return appState
//    }
//    static var mockEmptyAppState: AppState {
//        let appState = AppState()
//        appState.userProfile = MockData.mockUserProfileJoris
//        return appState
//    }
//    static var mockFirebaseController: FirebaseController {
//        let firebaseController = FirebaseController()
//        firebaseController.appState = mockAppState
//        return firebaseController
//    }
//    static var mockProfileController: ProfileController {
//        let profileController = ProfileController()
//        profileController.appState = mockAppState
//        profileController.firebaseController = mockFirebaseController
//        profileController.configure()
//        return profileController
//    }
//    static var mockEmptyProfileController: ProfileController {
//        let profileController = ProfileController()
//        profileController.appState = mockAppState
//        profileController.firebaseController = mockFirebaseController
//        return profileController
//    }
//
//    static let mockOnboardingController = OnboardingController()
//
//    static let mockChatController = ChatController()
//
////    static let mockChannelOverview = ChannelOverview(id: "abcd-efgh",
////        createdAt: 1234567899, displayName: "Groupies",
////        description: "Description", avatar: "",
////        groupAdmin: "group_user", users: ["", ""],
////        messages: [Message(id: ""), Message(id: "")])
// }
