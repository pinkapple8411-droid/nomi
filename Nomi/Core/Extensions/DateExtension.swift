import Foundation

extension Date {

    private static let shortTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "kk:mm"
        formatter.timeZone = .current
        return formatter
    }()

    private static let longDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        formatter.timeZone = .current
        return formatter
    }()

    public static func diff(lhs: Date, rhs: Date) -> TimeInterval {
        return lhs.timeIntervalSinceReferenceDate - rhs.timeIntervalSinceReferenceDate
    }

    public static func fromInt(_ timeIntervalSince1970: Int) -> Date {
        return Date(timeIntervalSince1970: TimeInterval(timeIntervalSince1970))
    }

    public static func toStringDate(_ timestamp: Int) -> String {
        return longDateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(timestamp)))
    }

    public static func toChannelOverviewDateTimeFormat(_ timestamp: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))

        if Calendar.current.isDateInToday(date) {
            return shortTimeFormatter.string(from: date)
        } else if Calendar.current.isDateInYesterday(date) {
            return NSLocalizedString("chats_overview_chat_send_yesterday", comment: "")
        } else {
            return longDateFormatter.string(from: date)
        }
    }
}
