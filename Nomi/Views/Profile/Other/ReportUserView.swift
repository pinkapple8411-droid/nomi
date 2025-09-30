import Foundation
import SwiftUI

struct ReportUserView: View {
    var reportProfileID: String
    var reportingProfileID: String

    @StateObject var keyboardManager = KeyboardManager()
    @State private var reportReason: String = ""
    @Binding var isReporting: UserProfile?
    @State var showAlert: Bool = false

     var body: some View {
         PageWrapper(
            toolbar: {
                ToolBar(
                    title: "\(isReporting?.firstName ?? "dit profiel") rapporteren",
                    fontSize: Font.largeTitle,
                    style: .buttonTitleButton,
                    leftButton: {
                        Button {
                            isReporting = nil
                        } label: {
                            Image(systemName: "chevron.left")
                                .imageScale(.large)
                                .foregroundColor(Color.black)
                        }
                    }
                )
                .padding(.top, 40)
            },
            content: {
                VStack {
                    VStack(alignment: .leading) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Waarom wil je \(isReporting?.firstName ?? "dit profiel") rapporteren?")
                                .font(.subTitle)
                                .foregroundColor(Color.black)
                            TextEditor(text: $reportReason)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .fill(.white, opacity: 0.7, strokeWidth: 0.3, strokeColor: .gray)
                                )
                                .lineLimit(5)
                                .multilineTextAlignment(.leading)
                                .frame(minHeight: 85, maxHeight: 150)
                        }
                    }
                    Spacer()
                    CustomButton(
                        NSLocalizedString("sending", comment: ""),
                        action: {
                            submitReport(
                                reportprofileid: reportProfileID,
                                reportingprofileid: reportingProfileID,
                                reportReason: reportReason
                            )
                            showAlert = true
                        },
                        disabled: reportReason.isEmpty
                    )
                    .alert(isPresented: $showAlert) {
                        return Alert(
                            title: Text(NSLocalizedString("report_send", comment: "")),
                            dismissButton: .default(Text("Sluiten")) {
                                isReporting = nil
                            })
                    }
                }
                .padding(.vertical, 20)
            }
         )
     }

     func submitReport(reportprofileid: String, reportingprofileid: String, reportReason: String) {
         ReportController.reportProfile(reportedUser: reportProfileID, userId: reportingProfileID, reason: reportReason)
     }
 }
