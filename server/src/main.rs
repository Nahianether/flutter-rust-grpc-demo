mod service;

use tonic::transport::Server;

pub mod proto {
    tonic::include_proto!("notes");
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    tracing_subscriber::fmt().init();

    let addr = "[::1]:50051".parse()?;
    let svc = service::NotesImpl::default();

    tracing::info!("NotesService listening on {addr}");

    Server::builder()
        .add_service(proto::notes_service_server::NotesServiceServer::new(svc))
        .serve(addr)
        .await?;

    Ok(())
}
