import Foundation

enum DotEnv {
    static func value(for key: String) -> String? {
        if let fromProcess = ProcessInfo.processInfo.environment[key], !fromProcess.isEmpty {
            return fromProcess
        }

        let candidates = candidateURLs()
        for url in candidates {
            guard let content = try? String(contentsOf: url, encoding: .utf8) else { continue }
            if let value = parse(content: content, key: key) {
                return value
            }
        }

        return nil
    }

    private static func parse(content: String, key: String) -> String? {
        for rawLine in content.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty, !line.hasPrefix("#") else { continue }
            guard let separator = line.firstIndex(of: "=") else { continue }

            let currentKey = String(line[..<separator]).trimmingCharacters(in: .whitespaces)
            guard currentKey == key else { continue }

            var value = String(line[line.index(after: separator)...]).trimmingCharacters(in: .whitespaces)
            if value.hasPrefix("\""), value.hasSuffix("\""), value.count >= 2 {
                value.removeFirst()
                value.removeLast()
            }
            return value
        }
        return nil
    }

    private static func candidateURLs() -> [URL] {
        var urls: [URL] = []

        // Preferred filename in app folder.
        if let bundleURL = Bundle.main.url(forResource: "app", withExtension: "env") {
            urls.append(bundleURL)
        }

        // Fallback for local debug runs based on source file path.
        #if DEBUG
        let sourceDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        // Core/Config -> app root
        let appRoot = sourceDir.deletingLastPathComponent().deletingLastPathComponent()
        urls.append(appRoot.appendingPathComponent(".env"))
        #endif

        return urls
    }
}
