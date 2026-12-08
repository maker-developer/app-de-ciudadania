import SwiftUI

enum AppTab: Hashable {
    case home, study, test, cases
}

struct RootView: View {
    @State private var tab: AppTab = .home

    var body: some View {
        TabView(selection: $tab) {
            HomeView(selectedTab: $tab)
                .tabItem { Label("Inicio", systemImage: "house.fill") }
                .tag(AppTab.home)

            StudyView()
                .tabItem { Label("Estudiar", systemImage: "rectangle.stack.fill") }
                .tag(AppTab.study)

            TestHomeView()
                .tabItem { Label("Simulacro", systemImage: "checkmark.seal.fill") }
                .tag(AppTab.test)

            CasesView()
                .tabItem { Label("Mis casos", systemImage: "doc.text.magnifyingglass") }
                .tag(AppTab.cases)
        }
    }
}
