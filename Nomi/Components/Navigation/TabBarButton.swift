import Foundation
import SwiftUI

struct TabBarButton: View {
    var tabItem: TabBarItem
    var isActive: Bool

    var body: some View {
        GeometryReader { geo in
            VStack(alignment: .center, spacing: 5) {
                Image(systemName: (isActive) ? tabItem.iconActive : tabItem.iconInactive)
                    .font(Font.system(size: 20))
                    .foregroundColor((isActive) ? Color("nomi_appbar_text_active") : Color("nomi_appbar_text"))

                Text(NSLocalizedString(tabItem.name, comment: ""))
                    .font(Font.tabBar)
                    .foregroundColor((isActive) ? Color("nomi_appbar_text_active") : Color("nomi_appbar_text"))
                    .padding(.bottom, 15)
            }.frame(width: geo.size.width, height: geo.size.height)
        }.foregroundColor(Color("nomi_appbar_text"))
    }
}
