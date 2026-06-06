fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Use a vendored protoc binary so contributors don't need to install
    // protobuf-compiler system-wide.
    let protoc = protoc_bin_vendored::protoc_bin_path()?;
    std::env::set_var("PROTOC", protoc);

    tonic_build::configure()
        .build_server(true)
        .build_client(false)
        .compile_protos(&["../proto/notes.proto"], &["../proto"])?;
    Ok(())
}
