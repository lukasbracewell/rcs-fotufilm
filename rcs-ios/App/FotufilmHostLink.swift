/// Keeps the upstream C host ABI in the iOS application image.
/// The Dart FFI layer resolves these symbols with DynamicLibrary.process().
@_cdecl("rcs_fotufilm_host_link_anchor")
public func rcsFotufilmHostLinkAnchor() -> Int32 {
    fotufilm_api_version()
}
