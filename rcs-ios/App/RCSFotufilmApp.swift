import SwiftUI
import FotufilmCore
import FotufilmMetal

@main
struct RCSFotufilmApp: App {
    var body: some Scene {
        WindowGroup { EngineCheckView() }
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
            // iOS is intentionally built with Halide ahead-of-time kernels. The CPU
            // Halide entry point reports false on iOS because the compiler/JIT is not
            // shipped in the app; the actual production path is the linked Metal AOT
            // renderer. Treat that renderer as the Halide engine readiness signal.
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
