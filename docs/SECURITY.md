# Security Guidelines

This project is intentionally minimal. Apply the following controls before exposing it to the Internet.

## Mandatory Controls

- **Input validation**: Use Multer's `fileFilter` to whitelist `ALLOWED_MIME_TYPES` and set `limits.fileSize = MAX_FILE_SIZE`.
- **Safe filenames**: Generate UUID-based filenames and keep original extension. Never trust client-sent paths.
- **Static serving**: Serve only from `UPLOAD_DIR` via `express.static('/uploads', ...)`. Prevent directory traversal.
- **CORS & Headers**: Configure `CORS_ORIGIN`. Add `helmet()` for secure defaults.
- **Rate limiting**: Protect upload/list/delete endpoints with `express-rate-limit` (`RATE_LIMIT_WINDOW_MS`, `RATE_LIMIT_MAX`).
- **Error handling**: Centralize error handler; do not leak stack traces in production.
- **Access control (optional)**: If needed, add JWT auth (e.g., `Authorization: Bearer <token>`) to protect endpoints.

## Optional Controls

- **Antivirus scanning**: Scan with ClamAV (`CLAMAV_HOST`/`CLAMAV_PORT`). Quarantine or reject infected files.
- **Content transformation**: Strip embedded metadata for sensitive images/documents.
- **Audit logs**: Log uploads/deletions with user/context. Retain according to policy.
- **Object storage**: Offload files to S3/MinIO with server-side encryption and lifecycle policies.
- **WAF & DDoS**: Place behind reverse proxy (Nginx/Traefik) with basic WAF rules and request limits.

## GDPR/Privacy

- Store only data required to provide the service.
- Document retention and deletion policies.
- Provide an export/delete mechanism if personal data is stored in filenames/metadata.
