import SwiftUI

public class TimeService: ObservableObject {

    func hasNewDayStarted(startTime: Int, endTime: Int) -> Bool {
        let epocStart = TimeInterval(startTime)
        let convertedStart = Date(timeIntervalSince1970: epocStart)

        let epocEnd = TimeInterval(endTime)
        let convertedEnd = Date(timeIntervalSince1970: epocEnd)

        let currentCalendar = Calendar.current
        let previousDay = currentCalendar.component(.day, from: convertedStart)
        let currentDay = currentCalendar.component(.day, from: convertedEnd)

        return previousDay != currentDay
    }

    func unixTimestampToDateString(startTime: String, asDateFormat: Bool?) -> String {
        let epocStart = TimeInterval(startTime)
        let convertedStart = Date(timeIntervalSince1970: epocStart!)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = asDateFormat == true ? "yyyy-MM-dd" : "EEEE dd MMM"
        dateFormatter.locale = NSLocale.current
        let str_date = dateFormatter.string(from: convertedStart)
        return str_date
    }

}
