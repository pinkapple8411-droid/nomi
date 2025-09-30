import Foundation
import SwiftUI
import FirebaseAuth
import FirebaseDatabase
struct EventsView: View {

    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController

    @State var selectedEvent: Event?

    var body: some View {
        NavigationView {
            PageWrapper(
                toolbar: {
                    ToolBar(title: NSLocalizedString("tab_events", comment: ""), imageName: "jess_juicht", style: .titleLeftIconRight)
                },
                content: {
                    VStack(spacing: 10) {
                        if appState.events.count == 0 {
                            Text(NSLocalizedString("event_overview_no_events", comment: ""))
                        }
                        if let user = appState.userProfile {
                            ForEach(appState.events.values.filter {
                                $0.targetAudience == "everyone" ||
                                ($0.targetAudience == "parent" && user.isParent) ||
                                ($0.targetAudience == "child" && !user.isParent) }.sorted(by: { eventOne, eventTwo in
                                    eventOne.startTime <
                                        eventTwo.startTime
                                }), id: \.self.id) { event in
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
                                            photoUrl: event.photo_urls

                                        )
                                    }
                                    .id(event.id)
                                    .buttonStyle(PlainButtonStyle())
                                    .padding(5)
                                }
                                .accessibilityIdentifier("event")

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
                        selectedEvent: $selectedEvent,
                    )
            }
        }
        .navigationViewStyle(.stack)
        .onDisappear {
            selectedEvent = nil
        }
    }

    func unixTimestampToDay(startTime: String) -> String {
        let epocStart = TimeInterval(startTime)
        let convertedStart = Date(timeIntervalSince1970: epocStart!)
        let dataformatteur = DateFormatter()
        dataformatteur.dateFormat = "dd"
        dataformatteur.locale = NSLocale.current
        let str_date = dataformatteur.string(from: convertedStart)
        return str_date
    }
    func unixTimestampDayAsNumber(startTime: String) -> String {
        let epocStart = TimeInterval(startTime)
        let convertedStart = Date(timeIntervalSince1970: epocStart!)
        let dataformatteur = DateFormatter()
        dataformatteur.dateFormat = "EE"
        dataformatteur.locale = NSLocale.current
        let str_date = dataformatteur.string(from: convertedStart)
        return str_date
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

}
