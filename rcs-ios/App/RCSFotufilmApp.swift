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
            Text("Engine integration diagnostic — not the photo editor")
                .font(.caption).foregroundStyle(.secondary)
        }
        .padding()
        .preferredColorScheme(.dark)
        .task {
            let halide = FotufilmEngine.isHalideBackendAvailable
            let metal = HalideMetalFilmRenderer.shared != nil
            let count = FilmStock.presets.count
            report = "Halide: \(halide)\nMetal: \(metal)\nFilm stocks: \(count)"
            if !halide || !metal || count == 0 {
                report += "\nEngine readiness check failed."
            }
        }
    }
}
