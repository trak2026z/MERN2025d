# MERN File Upload Application

A production-ready file upload and management app built with the **MERN** stack (MongoDB, Express.js, React.js, Node.js).

## Features

- Single-file uploads (multipart/form-data)
- File list with metadata (name, size, type, upload date)
- Delete files
- Inline preview for images
- Upload progress bar
- Responsive UI
- Dockerized with `docker-compose`

## Tech Stack

- **Frontend:** React, Axios, `react-circular-progressbar`
- **Backend:** Node.js (Express), Mongoose, Multer, CORS, Helmet, express-rate-limit
- **Database:** MongoDB
- **Docs:** OpenAPI 3.1 (see `docs/openapi.yml`)

## Architecture (High-level)

```
+-----------+        POST /api/singleFile         +-----------+        write to         +-----------+
|  React    | ----------------------------------> |  Express  | ---------------------> |  Storage  |
|  client   |   GET /api/getSingleFiles           |  (Node)   |     Multer saves       | (uploads/)|
| (port 3000) <---------------------------------- | (port 5000)| <--------------------- |  static   |
+-----------+          JSON list                  +-----------+    GET /uploads/{file} +-----------+
         \                                                                      |
          \_________________________________ MongoDB (metadata) _______________/
```

## Quick Start (Docker)

1. Clone:
   ```bash
   git clone <repository-url>
   cd MERN2025d
   ```

2. Build & run:
   ```bash
   docker-compose up --build
   ```

3. Verify containers are running:
   ```bash
   docker-compose ps
   ```
   You should see 3 containers in "running" state:
   - mern2025d-frontend-1
   - mern2025d-backend-1
   - mern2025d-mongodb-1

4. Services:
   - Frontend: http://localhost:3000
   - Backend:  http://localhost:5000
   - MongoDB:  mongodb://localhost:27017

5. Monitoring logs:
   ```bash
   # All logs
   docker-compose logs -f

   # Frontend only
   docker-compose logs -f frontend

   # Backend only
   docker-compose logs -f backend
   ```

6. Restart single service:
   ```bash
   docker-compose restart backend
   ```

7. Stop:
   ```bash
   # Stop containers
   docker-compose down

   # Stop and remove volumes (removes MongoDB data)
   docker-compose down -v
   ```

## API Testing (curl script)

The repository includes a helper script `scripts/api_curl.sh` for API testing.

1. Make the script executable:
   ```bash
   chmod +x scripts/api_curl.sh
   ```

2. Check available commands:
   ```bash
   ./scripts/api_curl.sh --help
   ```

3. Example testing workflow:

   a) Check API status:
   ```bash
   ./scripts/api_curl.sh info
   ```

   b) Upload test file:
   ```bash
   # Create sample file
   echo "test content" > test.txt
   
   # Upload file
   ./scripts/api_curl.sh upload test.txt
   ```

   c) List all files:
   ```bash
   ./scripts/api_curl.sh list
   ```

   d) Download file (use filePath from list response):
   ```bash
   ./scripts/api_curl.sh download uploads/test.txt downloaded.txt
   ```

   e) Delete file (use ID from list response):
   ```bash
   ./scripts/api_curl.sh delete 123456789
   ```

4. Testing with different backend URL:
   ```bash
   BACKEND_URL=http://custom-host:5000 ./scripts/api_curl.sh list
   ```

## Local Development (without Docker)

**Requirements:** Node.js ≥ 18, MongoDB

Backend:
```bash
cd mernserver
npm install
node index.js
```

Frontend:
```bash
cd mernclient
npm install
npm start
```

## API Overview

- `GET  /api/getSingleFiles` — list all uploaded files (metadata)
- `POST /api/singleFile` — upload a single file (`multipart/form-data`, field: `file`)
- `DELETE /api/{id}` — delete file by database id
- `GET  /uploads/{filePath}` — fetch a stored file (static serving)

See detailed reference and schemas in **`docs/API.md`** and **`docs/openapi.yml`**.

## Environment Variables

**Backend** (`.env`):
- `PORT` — app port (default: 5000)
- `MONGODB_URI` — Mongo connection string
- `UPLOAD_DIR` — directory for stored files (default: `uploads`)
- `MAX_FILE_SIZE` — max upload size in bytes (default: 10485760 for 10 MiB)
- `ALLOWED_MIME_TYPES` — comma-separated whitelist (e.g. `image/jpeg,image/png,application/pdf`)
- `CORS_ORIGIN` — allowed origin for browser clients
- `RATE_LIMIT_WINDOW_MS` — rate limiting window (ms)
- `RATE_LIMIT_MAX` — max requests per window
- `CLAMAV_HOST`/`CLAMAV_PORT` — optional, for antivirus scanning

**Frontend** (`mernclient/.env.development`):
- `REACT_APP_API_BASE_URL` — backend base URL (default: `http://localhost:5000`)
- `WATCHPACK_POLLING` — set to `true` when running in Docker

## Project Structure

```
MERN2025d/
├── mernclient/                # React frontend
│   ├── public/
│   ├── src/
│   │   ├── App.js
│   │   ├── FileUploadScreen.js
│   │   └── data/api.js
│   └── Dockerfile
├── mernserver/                # Express backend
│   ├── controllers/
│   ├── models/
│   ├── routes/
│   ├── uploads/               # Uploaded files (served as static)
│   └── Dockerfile
├── scripts/
│   └── api_curl.sh            # Helper script for API testing
└── docker-compose.yml
```

## Troubleshooting

### Docker Issues
- **Container not starting**: 
  ```bash
  docker-compose logs <service-name>
  ```
  Check logs for error details.

- **Port already in use**:
  ```bash
  # Check what's using the port (e.g., 5000)
  lsof -i :5000
  
  # Alternatively change port in docker-compose.yml
  ```

- **Volume issues**:
  ```bash
  # Clean all volumes and rebuild
  docker-compose down -v
  docker-compose up --build
  ```

### API Issues
- **CORS errors**: ensure `CORS_ORIGIN` matches the frontend origin.
- **413 Payload Too Large**: increase `MAX_FILE_SIZE` and Multer limits.
- **ENOENT when serving files**: confirm `UPLOAD_DIR` exists and the file path is correct.
- **Mongo connection**: verify `MONGODB_URI` and Mongo service is reachable.

### Upload Issues
- **404 error for uploaded files**: 
  ```bash
  # Check if uploads directory exists in container
  docker-compose exec backend ls -la uploads
  
  # Check permissions
  docker-compose exec backend ls -la
  ```

- **Upload error**:
  ```bash
  # Test API without frontend
  ./scripts/api_curl.sh upload test.txt
  
  # Check backend logs
  docker-compose logs -f backend
  ```
