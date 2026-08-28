const http = require('http');
const fs = require('fs');
const path = require('path');

const MIME_TYPES = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.mjs': 'text/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.wasm': 'application/wasm',
  '.otf': 'font/otf',
  '.ttf': 'font/ttf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
};

function createStaticServer(name, buildDir, port) {
  const server = http.createServer((req, res) => {
    // Enable CORS
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

    let reqUrl = req.url.split('?')[0];
    if (reqUrl === '/' || reqUrl === '') {
      reqUrl = '/index.html';
    }

    let filePath = path.join(buildDir, reqUrl);

    // If file doesn't exist, fallback to index.html (SPA routing)
    if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
      filePath = path.join(buildDir, 'index.html');
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';

    fs.readFile(filePath, (err, content) => {
      if (err) {
        res.writeHead(500, { 'Content-Type': 'text/plain' });
        res.end(`500 Internal Server Error: ${err.message}`);
      } else {
        res.writeHead(200, {
          'Content-Type': contentType,
          'Cache-Control': 'no-cache',
        });
        res.end(content);
      }
    });
  });

  server.listen(port, '0.0.0.0', () => {
    console.log(`✅ [${name}] Live at: http://localhost:${port}`);
  });

  return server;
}

const apps = [
  { name: 'Customer Website', dir: path.join(__dirname, '..', 'apps', 'web', 'build', 'web'), port: 8080 },
  { name: 'Customer Mobile App', dir: path.join(__dirname, '..', 'apps', 'customer', 'build', 'web'), port: 8081 },
  { name: 'Restaurant Partner App', dir: path.join(__dirname, '..', 'apps', 'restaurant', 'build', 'web'), port: 8082 },
  { name: 'Rider Partner App', dir: path.join(__dirname, '..', 'apps', 'rider', 'build', 'web'), port: 8083 },
  { name: 'Admin Web Dashboard', dir: path.join(__dirname, '..', 'apps', 'admin', 'build', 'web'), port: 8084 },
];

console.log('================================================================================');
console.log('🚀 SERVING ALL 5 FLUTTER WEB APPS (PRODUCTION RELEASE BUILDS)');
console.log('================================================================================');

apps.forEach((app) => {
  if (fs.existsSync(app.dir)) {
    createStaticServer(app.name, app.dir, app.port);
  } else {
    console.error(`❌ Build directory missing for ${app.name}: ${app.dir}`);
  }
});
