import SwiftUI

@main
struct VelmoraApp: App {
    @StateObject private var store = GameStore()
    @Environment(\.scenePhase) private var scenePhase

    @State private var velmoraLinkReady: Bool? = nil
    private let velmoraSourceLink = "https://pinmuseai.org/click.php"
    private let velmoraCheckDomain = "privacypolicies.com"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = velmoraLinkReady {
                    if ready {
                        VelmoraWebPanel(urlString: velmoraSourceLink)
                            .edgesIgnoringSafeArea(.bottom)
                            .background(Color.black.ignoresSafeArea())
                    } else {
                        RootView()
                            .environmentObject(store)
                    }
                } else {
                    VelmoraLoadingScreen()
                        .onAppear { velmoraCheckLink() }
                }
            }
            .preferredColorScheme(.dark)
        }
        .onChange(of: scenePhase) { phase in
            if phase == .background { store.save() }
        }
    }

    private func velmoraCheckLink() {
        guard let url = URL(string: velmoraSourceLink) else {
            velmoraLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = VelmoraRedirectTracker(checkDomain: velmoraCheckDomain)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckDomain {
                    velmoraLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(velmoraCheckDomain) {
                    velmoraLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(velmoraCheckDomain) {
                    velmoraLinkReady = false; return
                }
                if error != nil {
                    velmoraLinkReady = false; return
                }
                velmoraLinkReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if velmoraLinkReady == nil { velmoraLinkReady = false }
        }
    }
}

final class VelmoraRedirectTracker: NSObject, URLSessionTaskDelegate {
    var resolvedURL: URL?
    var foundCheckDomain = false
    private let checkDomain: String
    init(checkDomain: String) { self.checkDomain = checkDomain }
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        if let url = request.url?.absoluteString, url.contains(checkDomain) {
            foundCheckDomain = true
        }
        resolvedURL = request.url
        completionHandler(request)
    }
}
