# Performance

- Enable gzip and HTTP/2 at the reverse proxy.
- Cache `/uploads/*` on CDN with immutable filenames.
- Stream responses when serving large files.
- Use indexes on frequent filters (e.g., `createdAt`).
- Use code splitting in React and lazy-load gallery components.
