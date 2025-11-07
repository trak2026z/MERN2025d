# Backend (Express)

## Structure

```
mernserver/
├─ controllers/
├─ models/
├─ routes/
├─ uploads/
└─ index.js
```

## Model (Mongoose)

```js
// models/File.js
const mongoose = require('mongoose');

const fileSchema = new mongoose.Schema({
  originalName: { type: String, required: true },
  filename:     { type: String, required: true, unique: true },
  mimetype:     { type: String, required: true },
  size:         { type: Number, required: true },
  url:          { type: String, required: true }
}, { timestamps: { createdAt: true, updatedAt: false } });

module.exports = mongoose.model('File', fileSchema);
```

## Multer Configuration (example)

```js
const multer = require('multer');
const path = require('path');
const { v4: uuid } = require('uuid');

const uploadDir = process.env.UPLOAD_DIR || path.join(__dirname, 'uploads');
const allowed = (process.env.ALLOWED_MIME_TYPES || 'image/jpeg,image/png,application/pdf').split(',');
const maxSize = Number(process.env.MAX_FILE_SIZE || 10 * 1024 * 1024);

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadDir),
  filename: (_req, file, cb) => cb(null, `${uuid()}${path.extname(file.originalname)}`)
});

function fileFilter(_req, file, cb) {
  if (!allowed.includes(file.mimetype)) return cb(new Error('Unsupported media type'));
  cb(null, true);
}

module.exports = multer({ storage, fileFilter, limits: { fileSize: maxSize } });
```

## Static Files

```js
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));
```

## Hardening

```js
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');

app.use(helmet());
app.use(rateLimit({
  windowMs: Number(process.env.RATE_LIMIT_WINDOW_MS || 60_000),
  max: Number(process.env.RATE_LIMIT_MAX || 60)
}));
```

## OpenAPI/Swagger (optional)

```js
const swaggerUi = require('swagger-ui-express');
const yaml = require('yamljs');
const openapi = yaml.load(path.join(__dirname, '../docs/openapi.yml'));
app.use('/api/docs', swaggerUi.serve, swaggerUi.setup(openapi));
```
