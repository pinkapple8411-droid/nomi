import SwiftUI

struct InviteBar<Content: View>: View {

    typealias Action = () -> Void

    var approveAction: Action
    var denyAction: Action
    var content: Content

    init(approveAction: @escaping Action, denyAction: @escaping Action, @ViewBuilder content: () -> Content) {
        self.approveAction = approveAction
        self.denyAction = denyAction
        self.content = content()
    }
    var body: some View {
        ZStack(alignment: .trailing) {
            content
            HStack {
                CustomButton(
                    NSLocalizedString("group_invite_decline", comment: ""),
                    action: denyAction,
                    image: Image(systemName: "x.circle.fill"),
                    color: Color("nomi_error")
                )

                CustomButton(
                    NSLocalizedString("group_invite_accept", comment: ""),
                    action: approveAction,
                    image: Image(systemName: "checkmark.circle.fill"),
                    color: Color("nomi_button")
                )
            }
            .padding(10)
        }
    }
}
