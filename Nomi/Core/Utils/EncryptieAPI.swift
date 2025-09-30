import Foundation
import Firebase

struct EncryptionAPI {
    var apiUrl = Config.apiURL

    func apiCall(apiRoute: String, httpMethod: String, postString: String? = "", completion: @escaping (Result<[String: Any], Error>) -> Void) {

        guard let url = URL(string: apiUrl + apiRoute) else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = httpMethod

        if let postString = postString, !postString.isEmpty {
            request.httpBody = postString.data(using: .utf8)
        }
        getUserToken { (result) in
            switch result {
            case .success(let authToken):
                request.addValue("application/json", forHTTPHeaderField: "Accept")
                if let authToken = authToken {
                    request.addValue(authToken, forHTTPHeaderField: "authtoken")
                }

                let task = URLSession.shared.dataTask(with: request) { data, response, error in
                    guard let data = data, error == nil else {
                        completion(.failure(error ?? NSError(domain: "Unknown Error", code: 0, userInfo: nil)))
                        return
                    }

                    do {
                        if let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                            if let httpResponse = response as? HTTPURLResponse {
                                if httpResponse.statusCode != 200 {
                                    if let errorMessage = jsonArray["message"] as? String {
                                        return completion(.failure(NSError(domain: errorMessage, code: 0, userInfo: nil)))
                                    }
                                }

                                completion(.success(jsonArray))
                            }
                        } else {
                            completion(.failure(NSError(domain: "Invalid Data", code: 0, userInfo: nil)))
                        }
                    } catch {
                        completion(.failure(error))
                    }
                }
                task.resume()
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func apiCall(apiRoute: String, httpMethod: String, postString: String? = "") async throws -> [String: Any] {
        guard let url = URL(string: apiUrl + apiRoute) else {
            throw NSError(domain: "Invalid URL", code: 0, userInfo: nil)
        }

        var request = URLRequest(url: url)
        request.httpMethod = httpMethod

        if let postString = postString, !postString.isEmpty {
            request.httpBody = postString.data(using: .utf8)
        }

        let authToken = try await getUserToken()

        request.addValue("application/json", forHTTPHeaderField: "Accept")
        if let authToken = authToken {
            request.addValue(authToken, forHTTPHeaderField: "authtoken")
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]

        if !(response is HTTPURLResponse) {
            throw NSError(domain: "Invalid Response", code: 0, userInfo: nil)
        }

        let httpResponse = response as? HTTPURLResponse

        if httpResponse?.statusCode != 200 {
            if let errorMessage = jsonArray?["message"] as? String {
                throw NSError(domain: errorMessage, code: 0, userInfo: nil)
            }
        }

        return jsonArray!
    }

    func getUserToken() async throws -> String? {
        guard let user = Auth.auth().currentUser else {
            let error = NSError(domain: "com.yourapp", code: 401, userInfo: nil)
            throw error
        }

        let token = try await user.getIDTokenResult()

        return token.token
    }

    func getUserToken(completion: @escaping (Result<String?, Error>) -> Void) {
        guard let user = Auth.auth().currentUser else {
            let error = NSError(domain: "com.yourapp", code: 401, userInfo: nil)
            completion(.failure(error))
            return
        }

        user.getIDTokenResult { (idTokenResult, error) in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(idTokenResult?.token))
            }
        }
    }

    func postString(from parameters: [String: Any]) -> String {
        var components: [(String, String)] = []
        for key in parameters.keys.sorted(by: <) {
            let value = parameters[key]!
            if let arrayValue = value as? [Any] {
                for nestedValue in arrayValue {
                    components.append((key + "[]", "\(nestedValue)"))
                }
            } else {
                components.append((key, "\(value)"))
            }
        }
        let pairs = components.map { "\($0)=\($1)" }
        return pairs.joined(separator: "&")
    }
}
