const fs = require('fs');
const https = require('https');

const configPath = 'C:\\Users\\ASUS\\.config\\configstore\\firebase-tools.json';
const configData = JSON.parse(fs.readFileSync(configPath, 'utf8'));
const accessToken = configData.tokens.access_token;
const projectId = 'zomato-new-c6aae';

console.log(`Creating Cloud Firestore database for project: ${projectId}...`);

const postData = JSON.stringify({
  locationId: 'asia-south1',
  type: 'FIRESTORE_NATIVE',
});

const options = {
  hostname: 'firestore.googleapis.com',
  port: 443,
  path: `/v1/projects/${projectId}/databases?databaseId=(default)`,
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${accessToken}`,
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(postData),
  },
};

const req = https.request(options, (res) => {
  let body = '';
  res.on('data', (chunk) => (body += chunk));
  res.on('end', () => {
    console.log(`Response Status (${res.statusCode}):`, body);
  });
});

req.on('error', (e) => {
  console.error('X Error:', e.message);
});

req.write(postData);
req.end();
