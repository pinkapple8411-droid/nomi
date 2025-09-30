import Foundation
import Firebase
import SwiftUI

class ReportController: ObservableObject {
    static func reportProfile(reportedUser: String, userId: String, reason: String) {
        let databaseRef = Database.database().reference().child("reports").childByAutoId()

        guard
            let key = databaseRef.key
        else { return print(NomiError.guardError("ReportController -> reportProfile()")) }

        let timestamp = Date().timeIntervalSince1970

        let block = Report(id: key, report_string: reason, reported: reportedUser, reported_by: userId, timestamp: timestamp)

        databaseRef.setValue(block.toAnyObject(), withCompletionBlock: { error, _ in
            if let error = error {
              print("Data could not be saved: \(error).")
            }
        })
    }

    static func checkReports(reportedUser: String, userId: String) {
        let databaseRef = Database.database().reference().child("reports").childByAutoId()
        guard
            let key = databaseRef.key
        else { return print(NomiError.guardError("ReportController -> checkReports()")) }

        let timestamp = Date().timeIntervalSince1970

        return
    }

    static func reportProblem(userID: String, problemDescription: String, problemCategory: String) {
        let encryptionAPI = EncryptionAPI()

        var problemData = [
            "userID": userID,
            "problemDescription": problemDescription,
            "problemCategory": problemCategory,
            "timestamp": Date().timeIntervalSince1970
        ] as [String: Any]

        let dataToEncrypt = [
            "problemDescription": problemDescription,
            "problemCategory": problemCategory
        ]

        let encryptedData = encryptionAPI.postString(from: dataToEncrypt)

        encryptionAPI.apiCall(apiRoute: "/encrypt", httpMethod: "POST", postString: encryptedData) { result in
            switch result {
            case .success(let response):
                guard let responseDict = response["data"] as? [String: String] else {
                    return print("Encryption failed: no data returned")
                }

                problemData["problemDescription"] = responseDict["problemDescription"]
                problemData["problemCategory"] = responseDict["problemCategory"]

                let databaseRef = Database.database().reference().child("general-reports").childByAutoId()
                databaseRef.setValue(problemData)
            case .failure(let error):
                print("Encryption failed: \(error)")
            }
        }
    }
}
