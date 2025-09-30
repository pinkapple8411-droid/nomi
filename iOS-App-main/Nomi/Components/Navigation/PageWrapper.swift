import SwiftUI

struct PageWrapper<ToolBar: View, Content: View, TextBar: View>: View {

    var toolbar: ToolBar
    var content: Content
    var textBar: TextBar
    @Binding var scrollToBottom: Bool

    @State private var contentID = UUID()
    @State private var scrollViewProxy: ScrollViewProxy?

    init(
        scrollToBottom: Binding<Bool> = .constant(false), // <- Binding!
        @ViewBuilder toolbar: () -> ToolBar,
        @ViewBuilder content: () -> Content
    ) where TextBar == EmptyView {
        self._scrollToBottom = scrollToBottom // <- let op de underscore _
        self.toolbar = toolbar()
        self.content = content()
        self.textBar = EmptyView()
    }

    init(
        scrollToBottom: Binding<Bool> = .constant(false),
        @ViewBuilder toolbar: () -> ToolBar,
        @ViewBuilder content: () -> Content,
        @ViewBuilder textBar: () -> TextBar
    ) {
        self._scrollToBottom = scrollToBottom
        self.toolbar = toolbar()
        self.content = content()
        self.textBar = textBar()
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                VStack {
                    Image("page_banner")
                        .resizable()
                        .scaledToFill()
                        .frame(width: UIScreen.main.bounds.width, height: 100)
                        .edgesIgnoringSafeArea(.top)
                }
                .frame(width: UIScreen.main.bounds.width, height: 20)

                HStack {
                    toolbar
                }
                .padding(.horizontal, 15)
                .padding(.top, 20)

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack {
                            content
                                .padding(.horizontal, 15)
                            Spacer()
                            Color.clear
                                .frame(height: 0)
                                .id(contentID)
                        }
                        .frame(minHeight: geometry.size.height - 120 - geometry.safeAreaInsets.bottom)
                        .onChange(of: scrollToBottom) { value in
                            if value {
                                proxy.scrollTo(contentID, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: scrollToBottom) { _ in
                        if scrollToBottom {
                            proxy.scrollTo(contentID, anchor: .bottom)
                            scrollToBottom = false
                        }
                    }
                }

                textBar
            }
        }
        .frame(maxHeight: .infinity)
    }
}
