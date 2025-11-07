const mongoose = require('mongoose');
const fs = require('fs');

const uri = process.env.MONGODB_URI || 'mongodb://mongodb:27017/fileupload';

mongoose.set('strictQuery', false);

module.exports = connectToMongoDB;

function connectToMongoDB() {
    mongoose.connect(uri)
        .then(() => console.log('Connected to MongoDB......'))
        .catch(err => console.error('Error connecting to MongoDB:', err));
}
