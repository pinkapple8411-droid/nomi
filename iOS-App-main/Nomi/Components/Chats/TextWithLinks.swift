import SwiftUI

struct TextWithLinks: View {
    var message: String

    var body: some View {
        let parts = splitTextAndLinks(text: message)

        VStack(alignment: .leading) {
            ForEach(parts, id: \.self) { part in
                if let url = URL(string: part), isValidURL(url) {
                    Link(part, destination: url)
                        .foregroundColor(.blue)
                } else {
                    Text(part)
                        .tracking(1)
                        .padding(.bottom, 2)
                }
            }
        }
    }

    private func splitTextAndLinks(text: String) -> [String] {
        var result: [String] = []
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let matches = detector?.matches(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)) ?? []
        var lastRangeEnd = text.startIndex

        for match in matches {
            if let range = Range(match.range, in: text) {
                if lastRangeEnd < range.lowerBound {
                    result.append(String(text[lastRangeEnd..<range.lowerBound]))
                }

                result.append(String(text[range]))
                lastRangeEnd = range.upperBound
            }
        }

        if lastRangeEnd < text.endIndex {
            result.append(String(text[lastRangeEnd..<text.endIndex]))
        }

        return result
    }

    private func isValidURL(_ url: URL) -> Bool {
        return url.scheme == "https"
    }
}
