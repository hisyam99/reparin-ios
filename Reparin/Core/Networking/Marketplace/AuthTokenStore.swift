import Foundation

final class AuthTokenStore: @unchecked Sendable {
    static let shared = AuthTokenStore()
    private let key = "marketplace.auth.token"
    private let lock = NSLock()

    var token: String? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return UserDefaults.standard.string(forKey: key)
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            if let newValue, !newValue.isEmpty {
                UserDefaults.standard.set(newValue, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
}
