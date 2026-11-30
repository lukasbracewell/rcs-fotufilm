import SwiftUI
import FotufilmCore
import FotufilmMetal

@main
struct RCSFotufilmApp: App {
    var body: some Scene {
        WindowGroup {
#if canImport(Flutter)
            FlutterEditorView()
#else
            EngineCheckView()
#endif
        }
    }
}

struct EngineCheckView: View {
    @State private var report = "Checking native engine…"

    var body: some View {
        VStack(spacing: 20) {
            Text("RCS FOTUFILM").font(.headline)
            Text(report).multilineTextAlignment(.center)
            Text("Native Halide/Metal integration diagnostic")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding()
        .preferredColorScheme(.dark)
        .task {
            let metal = HalideMetalFilmRenderer.shared != nil
            let stocks = FilmStock.presets.count
            let ready = metal && stocks > 0
            report = "Halide AOT: \(metal)\nMetal: \(metal)\nFilm stocks: \(stocks)"
            if ready {
                report += "\nEngine ready."
            } else {
                report += "\nEngine readiness check failed."
            }
        }
    }
}
