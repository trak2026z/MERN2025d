# Testing

## Unit Tests

- Validate controller logic (metadata persist, error handling).
- Mock Multer and Mongo operations.

## Integration Tests

- Spin up Mongo (Testcontainers) and test upload/list/delete flows.
- Verify static serving from `/uploads/*`.

## E2E

- Cypress/Playwright flow: open UI, upload file, see progress, preview image, delete file.

## Security Tests

- Upload disallowed MIME types and oversize files.
- Try directory traversal via file names (must be blocked).
