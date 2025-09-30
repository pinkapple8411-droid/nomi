import Foundation

extension String {
    public func asStringArray(separator: Character = ",") -> [String] {
        return self.split(separator: separator).map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) as String })
    }
}
