import Foundation
import SwiftUI

struct ChatDateDivider: View {

    var timesnewroman: String

    func unixTimestampTodateString(startTime: String) -> String {
        let epocStart = TimeInterval(startTime)
        let convertedStart = Date(timeIntervalSince1970: epocStart!)
        let dataformatteur = DateFormatter()
        dataformatteur.dateFormat = "dd-MM-yyyy"
        dataformatteur.locale = NSLocale.current
        let str_date = dataformatteur.string(from: convertedStart)
        return str_date
    }

    func checkDate (givenDate: String) -> String {
        let dataformatteur = DateFormatter()
        dataformatteur.dateFormat = "EEEE dd MMM"
        dataformatteur.locale = NSLocale.current
        let date_of_today = Date()
        let str_dateoftoday = dataformatteur.string(from: date_of_today)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: date_of_today)
        let str_yesterday = dataformatteur.string(from: yesterday!)

        if givenDate == str_dateoftoday {
            return NSLocalizedString("today", comment: "")
        } else if givenDate == str_yesterday {
            return NSLocalizedString("yesterday", comment: "")
        } else {
            return givenDate
        }
    }

    var body: some View {
        VStack {
            Text(checkDate(givenDate: timesnewroman))
                .padding(2)

        }
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(Color("nomi_appbar"))
        .foregroundColor(Color.gray)
        .clipShape(Capsule())
    }
}
