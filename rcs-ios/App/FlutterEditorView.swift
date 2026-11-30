#if canImport(Flutter)
import Flutter
import FlutterPluginRegistrant
import SwiftUI

/// Hosts the upstream FOTUFILM Flutter editor inside the native iOS shell.
/// The diagnostic target falls back to EngineCheckView when the Flutter
/// frameworks are not present; the Flutter workflow takes this path.
final class FotufilmFlutterHost: ObservableObject {
    let engine: FlutterEngine

    init() {
        engine = FlutterEngine(name: "fotufilm-editor")
        engine.run()
        GeneratedPluginRegistrant.register(with: engine)
    }
}

struct FlutterEditorView: UIViewControllerRepresentable {
    @StateObject private var host = FotufilmFlutterHost()

    func makeUIViewController(context: Context) -> FlutterViewController {
        FlutterViewController(engine: host.engine, nibName: nil, bundle: nil)
    }

    func updateUIViewController(_ controller: FlutterViewController, context: Context) {}
}
#endif
