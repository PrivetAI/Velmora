import SwiftUI

@main
struct BeastBreederLeagueApp: App {
    @StateObject private var store = GameStore()
    @Environment(\.scenePhase) private var scenePhase

    @State private var beastBreederLinkReady: Bool? = nil
    private let beastBreederSourceLink = "https://example.com"
    private let beastBreederCheckDomain = "example"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = beastBreederLinkReady {
                    if ready {
                        BeastBreederWebPanel(urlString: beastBreederSourceLink)
                            .edgesIgnoringSafeArea(.bottom)
                            .background(Color.black.ignoresSafeArea())
                    } else {
                        RootView()
                            .environmentObject(store)
                    }
                } else {
                    BeastBreederLoadingScreen()
                        .onAppear { beastBreederCheckLink() }
                }
            }
            .preferredColorScheme(.dark)
        }
        .onChange(of: scenePhase) { phase in
            if phase == .background { store.save() }
        }
    }

    private func beastBreederCheckLink() {
        guard let url = URL(string: beastBreederSourceLink) else {
            beastBreederLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = BeastBreederRedirectTracker(checkDomain: beastBreederCheckDomain)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckDomain {
                    beastBreederLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(beastBreederCheckDomain) {
                    beastBreederLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(beastBreederCheckDomain) {
                    beastBreederLinkReady = false; return
                }
                if error != nil {
                    beastBreederLinkReady = false; return
                }
                beastBreederLinkReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if beastBreederLinkReady == nil { beastBreederLinkReady = false }
        }
    }
}

final class BeastBreederRedirectTracker: NSObject, URLSessionTaskDelegate {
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
