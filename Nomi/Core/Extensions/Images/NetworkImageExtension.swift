import Combine
import Foundation
import UIKit

extension GroupImage {
    class ViewModel: ObservableObject {

        @Published var imageData: Data?
        @Published var isLoading = false

        @Published var imageView: UIImageView = UIImageView()

        private static let cache = NSCache<NSURL, NSData>()

        private var cancellabels = Set<AnyCancellable>()

        func loadImage(from url: URL?, completionHandler: @escaping () -> Void) {
            isLoading = true

            guard let url = url else {
                isLoading = false
                return
            }

            if let data = Self.cache.object(forKey: url as NSURL) {
                imageData = data as Data
                isLoading = false
                completionHandler()
                return
            }

            URLSession.shared.dataTaskPublisher(for: url)
                .map { $0.data }
                .replaceError(with: nil)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] in
                    if let data = $0 {
                        Self.cache.setObject(data as NSData, forKey: url as NSURL)
                        self?.imageData = data
                    }
                    self?.isLoading = false
                    completionHandler()
                }
                .store(in: &cancellabels)
        }
    }
}

extension NetworkImage {

    class ViewModel: ObservableObject {

        @Published var imageData: Data?
        @Published var isLoading = false

        @Published var imageView: UIImageView = UIImageView()

        private static let cache = NSCache<NSURL, NSData>()

        private var cancellabels = Set<AnyCancellable>()

        func loadImage(from url: URL?) {
            isLoading = true

            guard let url = url else {
                isLoading = false
                return
            }

            if let data = Self.cache.object(forKey: url as NSURL) {
                imageData = data as Data
                isLoading = false
                return
            }

            let config = URLSessionConfiguration.ephemeral
            config.httpShouldUsePipelining = false
            config.waitsForConnectivity = true
            config.httpMaximumConnectionsPerHost = 1
            config.networkServiceType = .responsiveData

            let session = URLSession(configuration: config)

            session.dataTaskPublisher(for: url)
                .map { $0.data }
                .replaceError(with: nil)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] data in
                    if let data = data {
                        Self.cache.setObject(data as NSData, forKey: url as NSURL)
                        self?.imageData = data
                    }
                    self?.isLoading = false
                }
                .store(in: &cancellabels)
        }
    }
}
