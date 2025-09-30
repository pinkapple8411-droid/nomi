import SwiftUI
import Foundation

struct AvatarPicker: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var firebaseController: FirebaseController

    @Binding var isOpen: Bool
    @Binding var selected: UIImage
    @Binding var selectedName: String

    var action: () -> Void

    let columnWidth: CGFloat = 100

    var body: some View {
        PageWrapper(
            toolbar: {
                ToolBar(
                    title: NSLocalizedString("choose_an_avatar", comment: ""),
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button(action: {
                            self.isOpen.toggle()
                        }, label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(Color.black)
                        })
                    }
                )
                .padding(.top, 20)
            },
            content: {
                VStack {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: columnWidth), spacing: 10)], spacing: 10) {
                            ForEach(avatarsList, id: \.self) { avatar in
                                Button(action: {
                                    selected = UIImage(named: avatar)!
                                    selectedName = avatar
                                    action()
                                    isOpen = false
                                }) {
                                    Image(avatar)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: columnWidth, height: columnWidth)
                                        .clipShape(Circle())
                                        .padding(5)
                                }
                                .frame(width: columnWidth, height: columnWidth)
                                .background(selectedName == avatar ? Color("nomi_appbar") : Color.clear)
                                .cornerRadius(12)
                            }
                        }
                    }
                }
                .padding()
            }
        )
    }
}
