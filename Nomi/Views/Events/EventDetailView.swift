import Foundation
import SwiftUI
import FirebaseAuth
import FirebaseDatabase

struct EventDetailView: View {
    @EnvironmentObject var eventController: EventsController
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController

    var photoUrl: [String]?
    @Binding var participants: [String: String]
    var title: String
    var description: String
    var startTime: NSDate
    var endTime: NSDate
    var place: String?
    var notConvertTime: String
    var theEvent: Event
    var meetLink: String?
    var targetAudience: String?
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM HH:mm"
        formatter.locale = Locale(identifier: "nl_NL")
        return formatter
    }
    @State var observableParticipanten: [String: String] = [:]
    @State var temp = false
    @Binding var selectedEvent: Event?

    @State var streamOrNot = false
    @State private var isClicked = false
    @State private var selectedProfile: UserProfile?
    @State private var coming = false

    func checkIfUrlIsYtValidOrNot() -> Bool {
        guard let firstUrl = photoUrl?.first, !firstUrl.isEmpty else {
             return false
         }

        let youtubeRegex = "(http(s)?:\\/\\/)?(www\\.|m\\.)?youtu(be\\.com|\\.be)(\\/watch\\?([&=a-z]{0,})(v=[\\d\\w]{1,}).+|\\/[\\d\\w]{1,})"
        let youtubeCheckResult = NSPredicate(format: "SELF MATCHES %@", youtubeRegex)

        return youtubeCheckResult.evaluate(with: firstUrl)
    }

    func getVideoID(from urlString: String) -> String? {
        guard let url = urlString.removingPercentEncoding else { return nil }
        do {
            let regex = try NSRegularExpression.init(pattern: "((?<=(v|V)/)|(?<=be/)|(?<=(\\?|\\&)v=)|(?<=embed/))([\\w-]++)", options: .caseInsensitive)
            let range = NSRange(location: 0, length: url.count)
            if let matchRange = regex.firstMatch(in: url, options: .reportCompletion, range: range)?.range {
                let matchLength = (matchRange.lowerBound + matchRange.length) - 1
                if range.contains(matchRange.lowerBound) &&
                    range.contains(matchLength) {
                    let start = url.index(url.startIndex, offsetBy: matchRange.lowerBound)
                    let end = url.index(url.startIndex, offsetBy: matchLength)

                    return String(url[start...end])
                }
            }
        } catch {
            print(error.localizedDescription)
        }
        return nil
    }

    func checkIfUserInEvent() {
        if let userId = appState.userProfile?.id {
            if let eventParticipants = theEvent.participants {
                for (theKey, _) in eventParticipants {
                    if theKey == userId {
                        isClicked = true
                        return
                    }
                }
            }
        }
        isClicked = false
    }

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: title,
                    imageName: "jess_juicht",
                    fontSize: .largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            selectedEvent = nil
                        } label: {
                            Image(systemName: "chevron.left")
                                .imageScale(.large)
                                .foregroundColor(Color.black)
                        }
                    }
                )
                .padding(.top, 20)
            },
            content: {
                VStack(alignment: .leading, spacing: 25) {
                    if streamOrNot == false {
                        if let firstPhotoUrl = photoUrl?.first, !firstPhotoUrl.isEmpty {
                            NetworkImage(networkURL: photoUrl![0])
                                .cornerRadius(12)
                                .frame(height: (UIScreen.main.bounds.width-30) * 9 / 16)
                                .frame(maxWidth: .infinity)
                        } else {
                            NetworkImage(networkURL: "")
                                .cornerRadius(12)
                                .frame(height: (UIScreen.main.bounds.width-30) * 9 / 16)
                                .frame(maxWidth: .infinity)
                        }

                    } else {
                        if photoUrl != nil {
                            VideoView(videoId: getVideoID(from: photoUrl![0])!)
                                .cornerRadius(12)
                                .frame(height: (UIScreen.main.bounds.width-30) * 9 / 16)
                                .frame(maxWidth: .infinity)
                        }
                    }

                    if meetLink != nil, meetLink != "", isClicked {
                        CustomButton(NSLocalizedString("come_call", comment: ""), action: {
                            if let url = URL(string: meetLink ?? "") {
                                UIApplication.shared.open(url)
                            }
                        })
                    }
                    let role = appState.userProfile?.isParent == true ? "children" : "parents"
                    let localizedRole = NSLocalizedString(role, comment: "")
                    let targetAudienceMessage = String(format: NSLocalizedString("all_users_can_join_the_event", comment: ""), localizedRole)
                    let message = targetAudience == "everyone" ? "\n\n\(targetAudienceMessage)" : ""

                    Text(description + message)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "mappin.and.ellipse")
                            Text(NSLocalizedString("event_detail_view_place", comment: ""))
                        }
                        .font(.largeTitle)
                        Text(place ?? "Niet bekend")
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "clock")
                            Text(NSLocalizedString("event_detail_view_date", comment: ""))
                        }
                        .font(.largeTitle)
                        Text((dateFormatter.string(from: startTime as Date)) + " t/m " + (dateFormatter.string(from: endTime as Date)))
                    }

                    VStack(alignment: .leading) {
                        Text(NSLocalizedString("event_detail_view_participants", comment: ""))
                            .font(.largeTitle)
                        if participants.count > 0, let user = appState.userProfile {
                            ScrollView(.horizontal) {
                                HStack {
                                    ForEach(participants.filter {
                                        guard let user = appState.userProfile(forUserId: $0.key) else {
                                            return false
                                        }
                                        return appState.checkIsParent(userId: $0.key)
                                    }, id: \.key) { key, _ in
                                        if let user = appState.userProfile(forUserId: key) {
                                            SmallUserItem(
                                                avatar: user.avatar,
                                                name: user.firstName
                                            )
                                            .onTapGesture {
                                                selectedProfile = user
                                            }
                                        }
                                    }
                                }
                            }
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
                        } else {
                            Text(NSLocalizedString("event_detail_no_events_desc", comment: ""))
                        }
                    }

                    VStack {
                        CustomButton(
                            isClicked ?
                            NSLocalizedString("event_detail_view_button_clicked", comment: "")
                            :  NSLocalizedString("event_detail_view_button_not_clicked", comment: ""),
                            action: {
                                isClicked.toggle()
                                let userId = Auth.auth().currentUser!.uid

                                if isClicked {
                                    eventController.joinEvent(eventId: theEvent.id, userId: userId)
                                    participants[userId] = appState.userProfile?.firstName
                                } else {
                                    eventController.leaveEvent(eventId: theEvent.id, userId: userId)
                                    participants.removeValue(forKey: userId)
                                }
                            },
                            disabled: appState.userProfile?.isInvisibleUser ?? false,
                            image: isClicked ? Image(systemName: "checkmark") : nil,
                            color: isClicked ? Color("green") : Color("peacockBlue"),
                            disabledColor: Color.gray
                        )
                        .onAppear {checkIfUserInEvent()}
                        .accessibilityIdentifier("join")

                        if let isInvisibleUser = appState.userProfile?.isInvisibleUser, isInvisibleUser {
                            Text(NSLocalizedString("invisible_user_event_participation", comment: ""))
                                .foregroundColor(Color.gray)
                        }
                    }
                }
                .onAppear {
                    streamOrNot = checkIfUrlIsYtValidOrNot()
                }

            }
        )
        .navigationBarHidden(true)
    }
}
