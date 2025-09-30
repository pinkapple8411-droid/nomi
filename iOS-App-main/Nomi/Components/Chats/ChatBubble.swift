import SwiftUI

struct ChatBubble: View {
    @EnvironmentObject var appState: AppState
    var message: Message
    var isCurrentUser: Bool
    var showName: Bool = false

    @State private var isImageExpanded = false
    @State private var selectedImage: UIImage?
    @State private var isImageLoading = false

    var body: some View {
        HStack {
            if !isCurrentUser {
                VStack {
                    Spacer()
                    if let userProfile = appState.userProfile(forUserId: message.senderId) {
                        HStack {
                            CustomImage(imageResource: userProfile.avatar)
                                .clipShape(Circle())
                        }
                        .frame(width: 30, height: 30)
                    }
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                if showName && !isCurrentUser {
                    Text(appState.userName(forUserId: message.senderId))
                        .tracking(1)
                        .font(.smallText)
                        .fontWeight(.medium)
                }

                HStack {
                    VStack(alignment: .leading) {
                        if let imageURLString = message.imageURL, let url = URL(string: imageURLString) {
                            FallbackImage(url: url)
                                .onTapGesture {
                                    isImageExpanded.toggle()
                                    loadImage(from: url)
                                }
                        }

                        if !message.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            TextWithLinks(message: message.message)
                        }
                    }

                    Spacer()
                    VStack {
                        Spacer()
                        Text(Date.fromInt(message.timestamp), style: .time)
                            .foregroundColor(Color.gray)
                    }
                }
            }
            .padding(12)
            .background(isCurrentUser ? Color("nomi_outgoing_message") : Color("nomi_incoming_message"))
            .clipShape(isCurrentUser ? RoundedCorner(radius: 16, corners: [.topLeft, .topRight, .bottomLeft]) : RoundedCorner(radius: 16, corners: [.topLeft, .topRight, .bottomRight]))
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75)
            .layoutPriority(1)
            if isCurrentUser {
                VStack {
                    Spacer()
                    if let userProfile = appState.userProfile(forUserId: message.senderId) {
                        HStack {
                            CustomImage(imageResource: userProfile.avatar)
                                .clipShape(Circle())
                        }
                        .frame(width: 30, height: 30)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: isCurrentUser ? .trailing : .leading)
        .sheet(isPresented: $isImageExpanded) {
            if let selectedImage = selectedImage {
                VStack {
                    Spacer()
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    Spacer()
                }
                .background(Color.white)
                .gesture(TapGesture().onEnded {
                    isImageExpanded = false
                })
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private var rightTriangle: some View {
        Image(systemName: "arrowtriangle.left.fill")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 20)
            .foregroundColor(Color("nomi_outgoing_message"))
            .rotationEffect(Angle(degrees: -154))
            .offset(x: -2, y: -5.45)
    }

    private var leftTriangle: some View {
        Image(systemName: "arrowtriangle.left.fill")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 20)
            .foregroundColor(Color("nomi_incoming_message"))
            .rotationEffect(Angle(degrees: 25))
            .offset(x: 2, y: 5.55)
    }

    private func loadImage(from url: URL) {
        isImageLoading = true
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    selectedImage = image
                    isImageLoading = false
                }
            } else {
                DispatchQueue.main.async {
                    isImageLoading = false
                }
            }
        }
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = 10
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
