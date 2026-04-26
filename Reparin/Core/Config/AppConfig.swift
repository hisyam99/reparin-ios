import Foundation

enum AppConfig {
    static var apiBaseURL: URL {
        let raw = DotEnv.value(for: "API_BASE_URL") ?? "http://127.0.0.1:8081"
        return URL(string: raw) ?? URL(string: "http://127.0.0.1:8081")!
    }
}
