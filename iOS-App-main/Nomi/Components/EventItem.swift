import Foundation
import SwiftUI

struct EventItem: View {
    @State private var isComing = false
    @State private var isntComing = false
    var name: String?
    var location: String?
    var startTime: NSDate?
    var endTime: NSDate?
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE d MMMM"
        formatter.locale = Locale(identifier: "nl_NL")
        return formatter
    }
    var fontSize: Font? = .largeTitle
    var photoUrl: [String]?

    var body: some View {
        VStack(alignment: .leading) {

            if let eventStartTime = startTime {
                Text((dateFormatter.string(from: eventStartTime as Date)).capitalized)
                    .font(fontSize)
            }
            VStack {
                VStack(alignment: .leading) {
                    if let imageUrls = photoUrl {
                        NetworkImage(networkURL: imageUrls[0])
                            .scaledToFill()
                            .frame(maxHeight: 192)
                            .clipped()
                    } else {
                        NetworkImage(networkURL: "")
                            .scaledToFill()
                            .frame(maxHeight: 192)
                            .clipped()
                    }
                    VStack(alignment: .leading) {
                        if let name = name {
                            Text(name)
                                .font(.mediumTitle)
                        }
                        if let location = location {
                            HStack {
                                Image(systemName: "mappin.and.ellipse")
                                Text("\(String(describing: location))")
                            }
                        }
                    }
                    .padding(10)
                    .padding(.bottom, 13)
                }
                .background(Color("nomi_appbar"))
            }
            .cornerRadius(12)
        }
    }
}
