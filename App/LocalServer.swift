import Foundation
import Network

/// Servidor HTTP mínimo (só loopback) que serve a pasta www do app.
/// Necessário porque a câmera só funciona em contexto seguro (http://localhost conta).
final class LocalServer {
    private var listener: NWListener?
    private let root: String

    init(root: String) { self.root = root }

    func start(ready: @escaping (UInt16) -> Void) {
        guard listener == nil else { return }
        do {
            let params = NWParameters.tcp
            params.requiredInterfaceType = .loopback
            let l = try NWListener(using: params, on: .any)
            l.stateUpdateHandler = { [weak l] state in
                if case .ready = state, let p = l?.port?.rawValue { ready(p) }
            }
            l.newConnectionHandler = { [weak self] c in self?.handle(c) }
            l.start(queue: .global())
            listener = l
        } catch {
            print("Erro ao iniciar o servidor: \(error)")
        }
    }

    private func handle(_ c: NWConnection) {
        c.start(queue: .global())
        c.receive(minimumIncompleteLength: 1, maximumLength: 8192) { [weak self] data, _, _, err in
            guard let self = self, let data = data, err == nil,
                  let req = String(data: data, encoding: .utf8),
                  let line = req.components(separatedBy: "\r\n").first else { c.cancel(); return }
            let parts = line.split(separator: " ")
            var path = parts.count > 1 ? String(parts[1]) : "/"
            if let q = path.firstIndex(of: "?") { path = String(path[..<q]) }
            path = path.removingPercentEncoding ?? path
            if path == "/" { path = "/index.html" }
            if path.contains("..") { self.send(c, "404 Not Found", "text/plain", Data("404".utf8)); return }
            if let body = FileManager.default.contents(atPath: self.root + path) {
                self.send(c, "200 OK", self.mime(path), body)
            } else {
                self.send(c, "404 Not Found", "text/plain", Data("404".utf8))
            }
        }
    }

    private func send(_ c: NWConnection, _ status: String, _ type: String, _ body: Data) {
        let head = "HTTP/1.1 \(status)\r\nContent-Type: \(type)\r\nContent-Length: \(body.count)\r\nConnection: close\r\nCache-Control: no-cache\r\n\r\n"
        var out = Data(head.utf8)
        out.append(body)
        c.send(content: out, completion: .contentProcessed { _ in c.cancel() })
    }

    private func mime(_ p: String) -> String {
        switch (p as NSString).pathExtension.lowercased() {
        case "html": return "text/html; charset=utf-8"
        case "js": return "text/javascript"
        case "wasm": return "application/wasm"
        case "json": return "application/json"
        default: return "application/octet-stream"
        }
    }
}
