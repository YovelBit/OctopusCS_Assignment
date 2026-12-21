const express = require('express');
const { MongoClient } = require('mongodb');

const app = express();
const client = new MongoClient(process.env.MONGO_URL || 'mongodb://mongo:27017');

app.get('/', async (req, res) => {
  const apples = await client.db('shop').collection('fruits').findOne({ name: 'apples' });
  res.send(`<h1>Hello world</h1><p>We have ${apples.qty} apples 🍎</p>`);
});

async function start() {
  await client.connect();
  app.listen(3000, () => console.log('listening on 3000'));
}
start();