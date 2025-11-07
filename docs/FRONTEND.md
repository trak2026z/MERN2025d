# Frontend (React)

## Overview

- `FileUploadScreen` handles file selection, upload (Axios), progress, and listing.
- `data/api.js` centralizes API calls using `REACT_APP_API_BASE_URL`.

## Sample Upload Call

```js
import axios from 'axios';

export async function uploadFile(file, onProgress) {
  const form = new FormData();
  form.append('file', file);
  const res = await axios.post(
    `${process.env.REACT_APP_API_BASE_URL || 'http://localhost:5000'}/api/singleFile`,
    form,
    {
      headers: { 'Content-Type': 'multipart/form-data' },
      onUploadProgress: e => onProgress?.(Math.round((e.loaded * 100) / e.total))
    }
  );
  return res.data.file;
}
```

## Dev Environment

Create `mernclient/.env.development`:
```
REACT_APP_API_BASE_URL=http://localhost:5000
WATCHPACK_POLLING=true
```
