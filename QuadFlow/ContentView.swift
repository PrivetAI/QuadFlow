import SwiftUI

enum TabItem: Int, CaseIterable {
    case matrix = 0
    case addTask = 1
    case listView = 2
    case archive = 3
    case insights = 4
    case settings = 5

    var label: String {
        switch self {
        case .matrix: return "Matrix"
        case .addTask: return "Add"
        case .listView: return "List"
        case .archive: return "Archive"
        case .insights: return "Insights"
        case .settings: return "Settings"
        }
    }
}

struct ContentView: View {
    @StateObject var store = TaskStore()
    @State private var selectedTab: TabItem = .matrix

    var body: some View {
        NavigationView {
            ZStack {
                Theme.deepNavy.ignoresSafeArea()
                VStack(spacing: 0) {
                    Group {
                        switch selectedTab {
                        case .matrix:
                            QuadFlowView()
                        case .addTask:
                            AddTaskView()
                        case .listView:
                            ListView()
                        case .archive:
                            ArchiveView()
                        case .insights:
                            InsightsView()
                        case .settings:
                            SettingsView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    customTabBar
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .environmentObject(store)
        .preferredColorScheme(.dark)
    }

    var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    VStack(spacing: 3) {
                        tabIcon(for: tab)
                            .frame(width: 22, height: 22)
                        Text(tab.label)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(selectedTab == tab ? Theme.cyan : .white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 2)
        .background(
            Theme.cardBg
                .shadow(color: Theme.electricBlue.opacity(0.1), radius: 8, y: -2)
        )
    }

    func tabIcon(for tab: TabItem) -> some View {
        let isActive = selectedTab == tab
        let color = isActive ? Theme.cyan : Color.white.opacity(0.4)
        return Group {
            switch tab {
            case .matrix:
                GridIcon().fill(color)
            case .addTask:
                PlusCircleIcon().stroke(color, lineWidth: 1.5)
            case .listView:
                ListIcon().fill(color)
            case .archive:
                ArchiveIcon().fill(color)
            case .insights:
                ChartIcon().fill(color)
            case .settings:
                GearIcon().fill(color)
            }
        }
    }
}
