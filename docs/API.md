# HTTP API

See `openapi.yml` for the full machine-readable spec.

## Endpoints

### GET /api/getSingleFiles
List all uploaded files.

**200 OK**
```json
[
  {
    "_id": "664b7e...",
    "originalName": "file.jpg",
    "filename": "uuid.jpg",
    "mimetype": "image/jpeg",
    "size": 12345,
    "url": "/uploads/uuid.jpg",
    "createdAt": "2025-01-01T12:00:00.000Z"
  }
]
```

### POST /api/singleFile
Upload one file.

- Content-Type: `multipart/form-data`
- Field: `file`

**201 Created**
```json
{
  "success": true,
  "file": {
    "_id": "664b7e...",
    "originalName": "file.jpg",
    "filename": "uuid.jpg",
    "mimetype": "image/jpeg",
    "size": 12345,
    "url": "/uploads/uuid.jpg",
    "createdAt": "2025-01-01T12:00:00.000Z"
  }
}
```

### DELETE /api/{id}
Delete a file by its database id.

**200 OK**
```json
{ "success": true }
```

### GET /uploads/{filePath}
Fetch a stored file. Returns the binary content with the appropriate `Content-Type`.

**200 OK**
_Binary response_

## Curl Examples

See `scripts/api_curl.sh` for ready-to-use commands.
