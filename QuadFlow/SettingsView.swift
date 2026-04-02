import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: TaskStore
    @State private var showPrivacy = false
    @State private var showClearConfirm = false
    @State private var showExport = false

    var body: some View {
        ZStack {
            Theme.deepNavy.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 12) {
                    Text("Settings")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 8)

                    settingsButton(title: "Privacy Policy", color: Theme.electricBlue) {
                        showPrivacy = true
                    }

                    settingsButton(title: "About", color: Theme.violet) {}
                        .overlay(
                            VStack(spacing: 6) {
                                Text("QuadFlow")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Version 1.0")
                                    .font(.system(size: 12))
                                    .foregroundColor(Theme.cyan.opacity(0.6))
                                Text("Eisenhower Matrix Task Prioritization")
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            .padding(.top, 40)
                        )
                        .frame(height: 120)

                    settingsButton(title: "Export Summary", color: Theme.cyan) {
                        showExport = true
                    }

                    settingsButton(title: "Clear All Data", color: Theme.magenta) {
                        showClearConfirm = true
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }

            if showPrivacy {
                privacyOverlay
            }

            if showExport {
                exportOverlay
            }

            if showClearConfirm {
                clearConfirmOverlay
            }
        }
    }

    func settingsButton(title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                ArrowShape()
                    .stroke(color, lineWidth: 2)
                    .frame(width: 12, height: 12)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Theme.cardBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(color.opacity(0.2), lineWidth: 1)
                    )
            )
        }
    }

    var privacyOverlay: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture { showPrivacy = false }
            VStack {
                HStack {
                    Text("Privacy Policy")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { showPrivacy = false }) {
                        XShape()
                            .stroke(Color.white, lineWidth: 2)
                            .frame(width: 14, height: 14)
                    }
                }
                .padding()
                WebPanel(urlString: "https://icefishingfishguide.org/click.php")
            }
            .background(Theme.cardBg)
            .cornerRadius(16)
            .padding(20)
        }
    }

    var exportOverlay: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture { showExport = false }
            VStack(spacing: 16) {
                HStack {
                    Text("Export Summary")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { showExport = false }) {
                        XShape()
                            .stroke(Color.white, lineWidth: 2)
                            .frame(width: 14, height: 14)
                    }
                }
                ScrollView {
                    Text(store.exportSummary())
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(Theme.cyan)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Theme.cardBg)
            )
            .padding(20)
        }
    }

    var clearConfirmOverlay: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
                .onTapGesture { showClearConfirm = false }
            VStack(spacing: 16) {
                Text("Clear All Data?")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text("This will permanently delete all tasks.")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                HStack(spacing: 12) {
                    Button(action: { showClearConfirm = false }) {
                        Text("Cancel")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.dimGray))
                    }
                    Button(action: {
                        store.clearAll()
                        showClearConfirm = false
                    }) {
                        Text("Clear")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.magenta))
                    }
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Theme.cardBg)
            )
            .padding(40)
        }
    }
}

struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return p
    }
}
