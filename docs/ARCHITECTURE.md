# Architecture

## Components

- **Client (React)**: Upload form with progress bar, file gallery, and delete actions.
- **API (Express/Node)**: Routes for upload, list, delete; static serving of files from `uploads/`.
- **Persistence (MongoDB)**: File metadata (original name, stored name, size, type, URL, timestamps).
- **Storage (Filesystem)**: Files stored under `UPLOAD_DIR` (default `uploads/`).

## Data Flow (Upload)

1. Client posts `multipart/form-data` with field `file` to `/api/singleFile`.
2. Multer validates and stores the file as `<uuid>.<ext>` under `UPLOAD_DIR`.
3. Controller persists a MongoDB record with metadata and public URL `/uploads/<uuid>.<ext>`.
4. API responds with JSON `{ success, file }`.

## Data Model (File metadata)

```json
{
  "_id": "ObjectId",
  "originalName": "holiday.jpg",
  "filename": "f0a9b2f1-...-a3.jpg",
  "mimetype": "image/jpeg",
  "size": 345678,
  "url": "/uploads/f0a9b2f1-...-a3.jpg",
  "createdAt": "2025-01-01T12:34:56.789Z"
}
```

## Scaling Considerations

- Separate static storage (e.g., S3, MinIO) using pre-signed URLs.
- Move file processing (virus scan, thumbnails) to async jobs (BullMQ/Redis).
- Introduce CDN for `/uploads/*`.
- Horizontal scale API behind a reverse proxy; persist sessions statelessly.
- Use Mongo indexes on `createdAt`, `mimetype`, and `originalName` for faster queries.
