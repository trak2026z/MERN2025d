const express = require('express')
const path = require('path');
const swaggerUi = require('swagger-ui-express');
const yaml = require('yamljs');
const app = express()
const fileRoutes = require('./routes/file-upload-routes');

const cors = require('cors');
const bodyParser = require('body-parser');

const port = process.env.PORT || 5000

const connectToMongoDB = require('./mongodb.connection'); // Zaimportuj moduł połączenia

// Load the OpenAPI spec (inside container the docs folder is mounted to /app/docs)
const openapiPath = path.join(__dirname, 'docs', 'openapi.yml');
const openapiSpec = yaml.load(openapiPath);

connectToMongoDB(); // Wywołaj funkcję połączenia

app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.use(cors()); 
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

app.get('/', (req, res) => {
  res.send('Hello World!')
})

// Serve the Swagger UI under /api/docs
app.use('/api/docs', swaggerUi.serve, swaggerUi.setup(openapiSpec));

app.use('/api', fileRoutes.routes);

app.listen(port, () => {
  console.log(`Example app listening on port ${port}`)
})