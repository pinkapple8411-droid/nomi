import SwiftUI
import Firebase
import FirebaseDatabase
import AVKit
import UIKit
import youtube_ios_player_helper
import Gifu
// import SDWebImageSwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController
    @EnvironmentObject var channelController: ChannelController
    @EnvironmentObject var chatController: ChatController
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var userController: UserController

    @StateObject private var imageLoader = ImageLoader()
    @StateObject private var timeService = TimeService()

    @State var inputurl: String = ""
    @State var isLiveOrNot: Bool = false
    var playerView: YTPlayerView!

    let mytime = Date()
    let formati = DateFormatter()

    @State private var selectedEvent: Event?

    public func checkForEventTodayCurrent() -> String {
        let currentDate = Date()
        let formati = DateFormatter()
        formati.dateFormat = "yyyy-MM-dd"
        let formattedCurrentDate = formati.string(from: currentDate)

        for event in appState.events.values where event.type == "livestream" {

            if formattedCurrentDate == timeService.unixTimestampToDateString(startTime: event.startTime, asDateFormat: true) {
                guard let photoURL = event.photo_urls?.first, !photoURL.isEmpty else {
                    return ""
                }

                let youtubeRegex = "(http(s)?:\\/\\/)?(www\\.|m\\.)?youtu(be\\.com|\\.be)(\\/watch\\?([&=a-z]{0,})(v=[\\d\\w]{1,}).+|\\/[\\d\\w]{1,})"
                let youtubeCheckResult = NSPredicate(format: "SELF MATCHES %@", youtubeRegex)

                if youtubeCheckResult.evaluate(with: photoURL) {
                    return getVideoID(from: photoURL)!
                }
            }
        }
        return "no stream"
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

    func getThumbnailPhoto(videoUrl: String) -> String {
        let youtubeRegex = "(http(s)?:\\/\\/)?(www\\.|m\\.)?youtu(be\\.com|\\.be)(\\/watch\\?([&=a-z]{0,})(v=[\\d\\w]{1,}).+|\\/[\\d\\w]{1,})"
        let youtubeCheckResult = NSPredicate(format: "SELF MATCHES %@", youtubeRegex)

        if youtubeCheckResult.evaluate(with: videoUrl) {
            let imgstring = " http://img.youtube.com/vi/" + getVideoID(from: videoUrl)! + "/0.jpg"
            return imgstring
        } else {
            return videoUrl
        }
    }

    func convertToDate(timestamp: String) -> Date? {
        guard let unixTimestamp = TimeInterval(timestamp) else {
            return nil
        }
        return Date(timeIntervalSince1970: unixTimestamp)
    }

    var body: some View {
        let favoriteUsers = userController.users.values.filter { user in
            appState.checkIsParent(userId: user.id) &&
            appState.userProfile?.favorites.contains(user.id) ?? false
        }

        NavigationView {
            PageWrapper(
                toolbar: {
                    ToolBar(title: NSLocalizedString("tab_home", comment: ""),
                            gifName: "Joy_Boks_filmje", style: .titleIconButton,
                            rightButton: {
                                if let userProfile = appState.userProfile {
                                    NavigationLink(destination: ProfileView(userProfile: userProfile)) {
                                        CustomImage(imageResource: userProfile.avatar)
                                            .aspectRatio(contentMode: .fit)
                                            .clipShape(Circle())
                                            .frame(width: 48, height: 48)
                                    }
                                    .accessibilityIdentifier("ProfileButton")
                                }
                            }
                        )
                        .foregroundColor(.black)
                        .accessibilityIdentifier("HomeViewTitle")
                },
                content: {
                    VStack(alignment: .leading, spacing: 20) {
                        if favoriteUsers.count > 0 {
                            HStack {
                                Text(NSLocalizedString("home_view_favorites_title", comment: ""))
                                    .font(Font.largeTitle)
                                    .accessibilityIdentifier("FavoritesTitle")
                                Spacer()
                            }
                            .padding(.top, 10)

                            ScrollView(.horizontal) {
                                HStack {
                                    ForEach(favoriteUsers, id: \.id) { friend in
                                        SmallUserItem(
                                            avatar: friend.avatar,
                                            name: friend.firstName
                                        )
                                        .foregroundColor(.black)
                                        .onTapGesture {
                                            navigationManager.currentChannelId = nil
                                            navigationManager.currentChannelType = nil
                                            if !appState.channelExists(forUserId: friend.id) {
                                                chatController.createChannel(friend)
                                            }

                                            navigationManager.currentMainView = .chats
                                            navigationManager.currentChannelType = .privateChat
                                            navigationManager.currentChannelId = appState.getChannel(forUserId: friend.id)?.id
                                        }
                                        .accessibilityIdentifier("\(friend.firstName) \(friend.lastName) Home")
                                    }
                                }
                            }
                        }
                        if let imageUrl = imageLoader.imageUrl {
                            CustomImage(imageResource: "\(imageUrl)")
                                .frame(width: UIScreen.main.bounds.width - 30)
                                .cornerRadius(10)
                        } else {
                            Image("home_ad")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: UIScreen.main.bounds.width - 30)
                                .cornerRadius(10)
                        }

                        if checkForEventTodayCurrent() != "no stream" {
                            VideoView(videoId: checkForEventTodayCurrent())
                        }

                        if let generalChannel = appState.general {
                            VStack(spacing: 10) {
                                HStack(alignment: .center) {
                                    Text(NSLocalizedString("home_live_general_chat_link", comment: ""))
                                        .font(.largeTitle)
                                        .foregroundColor(.black)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                                VStack {
                                    VStack {
                                        GroupChatItem(channel: generalChannel, largeItem: true)
                                            .padding(.horizontal, 10)
                                    }
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 5)
                                    )
                                    .cornerRadius(12)
                                }
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.1), lineWidth: 10)
                                )
                                .cornerRadius(12)
                            }
                            .onTapGesture {
                                navigationManager.currentChannelId = nil
                                navigationManager.currentChannelType = nil
                                navigationManager.currentMainView = .chats
                                navigationManager.currentChannelType = .generalChat
                                navigationManager.currentChannelId = generalChannel.id
                            }
                        }

                        let upcomingEvents = Array(appState.events.values.filter { event in
                            guard let endDate = convertToDate(timestamp: event.endTime),
                                  let user = appState.userProfile else {
                                return false
                            }

                            let audienceAllowed =
                                event.targetAudience == "everyone" ||
                                (event.targetAudience == "parent" && user.isParent) ||
                                (event.targetAudience == "child" && !user.isParent)

                            return endDate > Date() && audienceAllowed
                        }.sorted { eventOne, eventTwo in
                            guard let startDateOne = convertToDate(timestamp: eventOne.startTime), let startDateTwo = convertToDate(timestamp: eventTwo.startTime) else {
                                return false
                            }
                            return startDateOne < startDateTwo
                        }.prefix(1))
                        if !upcomingEvents.isEmpty {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(NSLocalizedString("upcoming_events_title", comment: ""))
                                    .font(.largeTitle)
                                let event = upcomingEvents[0]
                                let epocStart = TimeInterval(event.startTime)
                                let epocEnd = TimeInterval(event.endTime)
                                let convertedStart = NSDate(timeIntervalSince1970: epocStart!)
                                let convertedEnd = NSDate(timeIntervalSince1970: epocEnd!)
                                Button {
                                    selectedEvent = event
                                } label: {
                                    EventItem(
                                        name: event.name,
                                        location: event.location,
                                        startTime: convertedStart,
                                        endTime: convertedEnd,
                                        fontSize: .mediumTitle,
                                        photoUrl: event.photo_urls
                                    )
                                }
                            }
                        }
                    }
                }
            )
            .sheet(item: $selectedEvent) {event in
                EventDetailView(
                    photoUrl: event.photo_urls,
                    participants: .constant(event.participants ?? [:]),
                    title: event.name,
                    description: event.description,
                    startTime: NSDate(timeIntervalSince1970: TimeInterval(event.startTime)!),
                    endTime: NSDate(timeIntervalSince1970: TimeInterval(event.endTime)!),
                    place: event.location,
                    notConvertTime: event.startTime,
                    theEvent: event,
                    meetLink: event.meetLink,
                    targetAudience: event.targetAudience,
                    selectedEvent: $selectedEvent
                )
            }
            .onDisappear {
                selectedEvent = nil
            }
        }
        .foregroundColor(.black)
    }

}
