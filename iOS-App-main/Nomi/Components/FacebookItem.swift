import Foundation
import SwiftUI

struct BlurView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView()
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: .systemMaterial)
    }
}

extension View {
    func cardBackground() -> some View {
        self
            .multilineTextAlignment(.leading)
            .font(.caption)
            .lineLimit(1)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Color.clear)
    }
}
struct FacebookItem: View {
    var firstname: String
    var lastname: String
    var age: String
    var city: String

    var hobbies: [String]
    var bio: String
    var avatar: String
    var isParent: Bool
    var children: [String]

    @State public var actived = false

    @State private var showingAlert = false
    var body: some View {
        if isParent {
            HStack {
                CustomImage(imageResource: avatar)
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 75, height: 75)
                    .background(Color.clear)
                    .clipShape(Circle())
                    .padding(.leading, 10)
                VStack(alignment: .leading, spacing: 4) {
                    Text(firstname + " " + lastname)
                        .font(.subTitle)

                    HStack {
                        Image(systemName: "calendar")
                        Text("\(age) jaar oud")
                            .font(.smallText)
                    }
                    HStack {
                        Image(systemName: "mappin.and.ellipse")
                        Text("\(city)")
                            .font(.smallText)
                    }
                    HStack {
                        Image(systemName: "figure.and.child.holdinghands")
                        Text(children.joined(separator: ", "))
                            .font(.smallText)
                        Spacer()
                    }
                }
                .cardBackground()
                Image(systemName: "chevron.right")
                    .padding(.trailing, 10)
            }
            .background(Color("nomi_appbar_active_capsule").opacity(0.5))
            .cornerRadius(12)
            .frame(height: 100)
        } else {
            VStack(spacing: 0) {
                CustomImage(imageResource: avatar)
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 75, height: 75)
                    .background(Color.clear)
                    .clipShape(Circle())

                VStack(spacing: 4) {
                    Text(firstname.uppercased() + " " + lastname.uppercased())
                    Text("\(age) JAAR OUD")
                        .font(.tinyText)
                    Text(city.uppercased())
                        .font(.tinyText)
                    if isParent {
                        HStack {
                                Text(children.joined(separator: ", "))
                            Spacer()
                        }
                    }
                }
                .cardBackground()
            }
            .frame(maxWidth: 150)
            .frame(height: 175)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.black, lineWidth: 0.5)
            )
        }
    }
}
