import SwiftUI

@main
struct QuadFlowApp: App {
    @State private var quadFlowLinkReady: Bool? = nil
    private let quadFlowSourceLink = "https://icefishingfishguide.org/click.php"
    private let quadFlowCheckDomain = "freeprivacypolicy"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = quadFlowLinkReady {
                    if ready {
                        FullScreenWebView(urlString: quadFlowSourceLink)
                            .edgesIgnoringSafeArea(.all)
                    } else {
                        ContentView()
                    }
                } else {
                    ZStack {
                        Theme.deepNavy.ignoresSafeArea()
                        VStack(spacing: 16) {
                            GridIcon()
                                .fill(Theme.electricBlue)
                                .frame(width: 60, height: 60)
                            Text("QuadFlow")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .onAppear { checkLink() }
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private func checkLink() {
        guard let url = URL(string: quadFlowSourceLink) else {
            quadFlowLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = QuadFlowRedirectTracker(checkDomain: quadFlowCheckDomain)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckDomain {
                    quadFlowLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(self.quadFlowCheckDomain) {
                    quadFlowLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(self.quadFlowCheckDomain) {
                    quadFlowLinkReady = false; return
                }
                if error != nil {
                    quadFlowLinkReady = false; return
                }
                quadFlowLinkReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if quadFlowLinkReady == nil { quadFlowLinkReady = false }
        }
    }
}
