import SwiftUI

struct InfoView: View {
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject var appState: AppState

    @State private var selectedCategory: InfoCategory?
    @State private var navigate = false

    var startPage: Bool
    var title: String = ""
    var icon: String? = ""
    var link: String? = ""
    var infoChildren: [InfoCategory] = []

    func checkInfoIsParent(infoIsParent: Bool) -> Bool {
        if let user = appState.userProfile {
            return (!user.isParent && !infoIsParent) || user.isParent
        }
        return !infoIsParent

    }

    var body: some View {
        NavigationStack {
            PageWrapper(
                toolbar: {
                    ToolBar(
                        title: startPage ? NSLocalizedString("tab_info", comment: "") : title,
                        imageName: startPage ? "jess_leest" : icon ?? "",
                        style: startPage ? .titleLeftIconRight : .buttonTitleIcon,
                        leftButton: {
                            Button {
                                self.presentationMode.wrappedValue.dismiss()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .imageScale(.large)
                                    .foregroundColor(Color.black)
                            }
                        }
                    )
                    .foregroundColor(.black)
                    .accessibilityIdentifier(startPage ? "InfoPageTitle" :"\(title)CategoryTitle")
                },
                content: {
                    VStack {
                        ScrollView {
                            ForEach(infoChildren.filter { checkInfoIsParent(infoIsParent: $0.isParent) }) { child in
                                VStack {
                                    if child.infoChildren?.count ?? 0 > 0 {
                                         NavigationLink(
                                             destination: {
                                                InfoView(
                                                    startPage: false,
                                                    title: child.title ?? "",
                                                    icon: child.icon ?? "",
                                                    link: child.link ?? "",
                                                    infoChildren: child.infoChildren ?? [])
                                             },
                                             label: {
                                        InfoItemView(
                                            title: child.title ?? "",
                                            childrenCount: CGFloat(child.infoChildren?.count ?? 0),
                                            icon: child.icon ?? "")
                                                    .foregroundColor(Color.black)
                                             }
                                         )
                                         .accessibilityIdentifier("InfoItem\(child.title ?? "")")
                                    } else if child.link != "" && child.link != nil {
                                        InfoItemView(
                                            title: child.title ?? "",
                                            childrenCount: CGFloat(child.infoChildren?.count ?? 0),
                                            icon: child.icon ?? "")
                                        .onTapGesture {
                                            if let url = URL(string: child.link ?? "") {
                                                UIApplication.shared.open(url)
                                            }
                                        }
                                        .accessibilityIdentifier("InfoItem\(child.title ?? "")")
                                    }
                                }
                            }
                        }
                    }
                })
            .navigationBarHidden(true)
        }
        .navigationBarHidden(true)
    }
}
