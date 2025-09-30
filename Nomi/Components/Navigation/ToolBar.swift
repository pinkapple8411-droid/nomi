import SwiftUI

struct ToolBar<RightButton: View, LeftButton: View>: View {

    var title: String
    var fontSize: Font
    var imageName: String?
    var gifName: String?
    var maxImageHeight: CGFloat = 50
    var style: ToolBarStyle
    var leftButton: LeftButton
    var rightButton: RightButton

    init(
        title: String,
        imageName: String? = nil,
        gifName: String? = nil,
        maxImageHeight: CGFloat = 50,
        fontSize: Font = Font.headline,
        style: ToolBarStyle,
        @ViewBuilder leftButton: () -> LeftButton = { EmptyView() },
        @ViewBuilder rightButton: () -> RightButton = { EmptyView() }
    ) {
        self.title = title
        self.imageName = imageName
        self.gifName = gifName
        self.maxImageHeight = maxImageHeight
        self.fontSize = fontSize
        self.style = style
        self.leftButton = leftButton()
        self.rightButton = rightButton()
    }

    var body: some View {
        VStack {
            HStack {
                switch style {
                case .titleLeftIconRight:
                    Text(title)
                        .font(fontSize)
                        .foregroundColor(Color.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    iconView()

                case .titleIconButton:
                    Text(title)
                        .font(fontSize)
                        .foregroundColor(Color.black)
                    iconView()
                    Spacer()
                    rightButton

                case .buttonTitleButton:
                    if leftButton is EmptyView { Spacer() } else { leftButton }
                    Text(title)
                        .font(fontSize)
                        .foregroundColor(Color.black)
                        .frame(maxWidth: .infinity, alignment: .center)
                    if rightButton is EmptyView { Spacer() } else { rightButton }

                case .buttonTitleIconButton:
                    if leftButton is EmptyView { Spacer() } else { leftButton }
                    HStack {
                        Text(title)
                                .font(fontSize)
                                .foregroundColor(.black)
                        if !(iconView() is EmptyView) {
                            iconView()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)

                    if rightButton is EmptyView { Spacer() } else { rightButton }

                case .buttonTitleIcon:
                    if leftButton is EmptyView { Spacer() } else { leftButton }
                    Text(title)
                        .font(fontSize)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .center)
                    if iconView() is EmptyView { Spacer() } else { iconView() }
                }

            }
        }
        .padding(.bottom, 10)
    }

    @ViewBuilder
    private func iconView() -> some View {
        if let imageName = imageName {
            Image(imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: maxImageHeight)
        } else if let gifName = gifName {
            GifView(gifName: gifName)
                .frame(width: 50, height: 0)
                .offset(x: 0, y: -20)
        }
    }
}
