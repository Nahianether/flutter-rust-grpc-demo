use std::collections::HashMap;
use std::pin::Pin;
use std::sync::Arc;
use tokio::sync::{broadcast, Mutex};
use tokio_stream::wrappers::ReceiverStream;
use tokio_stream::{Stream, StreamExt};
use tonic::{Request, Response, Status, Streaming};

use crate::proto::notes_service_server::NotesService;
use crate::proto::{
    note_update, CreateNoteRequest, GetNoteRequest, ListNotesRequest, Note, NoteUpdate,
    WatchEvent,
};

#[derive(Clone)]
pub struct NotesImpl {
    store: Arc<Mutex<HashMap<String, Note>>>,
    tx: broadcast::Sender<NoteUpdate>,
}

impl Default for NotesImpl {
    fn default() -> Self {
        let (tx, _) = broadcast::channel(64);
        Self {
            store: Arc::new(Mutex::new(HashMap::new())),
            tx,
        }
    }
}

#[tonic::async_trait]
impl NotesService for NotesImpl {
    async fn create_note(
        &self,
        req: Request<CreateNoteRequest>,
    ) -> Result<Response<Note>, Status> {
        let r = req.into_inner();
        let now = chrono::Utc::now().timestamp();
        let note = Note {
            id: uuid::Uuid::new_v4().to_string(),
            title: r.title,
            body: r.body,
            created_at: now,
            updated_at: now,
        };
        self.store.lock().await.insert(note.id.clone(), note.clone());
        let _ = self.tx.send(NoteUpdate {
            kind: note_update::Kind::Created as i32,
            note: Some(note.clone()),
        });
        Ok(Response::new(note))
    }

    async fn get_note(
        &self,
        req: Request<GetNoteRequest>,
    ) -> Result<Response<Note>, Status> {
        let id = req.into_inner().id;
        let store = self.store.lock().await;
        let note = store.get(&id).cloned().ok_or_else(|| Status::not_found("note"))?;
        Ok(Response::new(note))
    }

    type ListNotesStream = Pin<Box<dyn Stream<Item = Result<Note, Status>> + Send>>;

    async fn list_notes(
        &self,
        req: Request<ListNotesRequest>,
    ) -> Result<Response<Self::ListNotesStream>, Status> {
        let limit = req.into_inner().limit.max(1).min(500) as usize;
        let notes: Vec<Note> = self.store.lock().await.values().cloned().take(limit).collect();

        let (tx, rx) = tokio::sync::mpsc::channel(16);
        tokio::spawn(async move {
            for n in notes {
                if tx.send(Ok(n)).await.is_err() {
                    break;
                }
            }
        });

        Ok(Response::new(Box::pin(ReceiverStream::new(rx))))
    }

    type WatchNotesStream = Pin<Box<dyn Stream<Item = Result<NoteUpdate, Status>> + Send>>;

    async fn watch_notes(
        &self,
        req: Request<Streaming<WatchEvent>>,
    ) -> Result<Response<Self::WatchNotesStream>, Status> {
        let mut rx = self.tx.subscribe();
        let mut events = req.into_inner();

        let (out_tx, out_rx) = tokio::sync::mpsc::channel(16);

        tokio::spawn(async move {
            loop {
                tokio::select! {
                    Ok(update) = rx.recv() => {
                        if out_tx.send(Ok(update)).await.is_err() { break; }
                    }
                    Some(_event) = events.next() => {
                        // v0.1 — events are accepted but not yet acted on.
                    }
                    else => break,
                }
            }
        });

        Ok(Response::new(Box::pin(ReceiverStream::new(out_rx))))
    }
}
