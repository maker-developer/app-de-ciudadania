import SwiftUI

@main
struct CiudadaniaApp: App {
    @State private var study = StudyStore()
    @State private var cases = CaseStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(study)
                .environment(cases)
        }
    }
}
