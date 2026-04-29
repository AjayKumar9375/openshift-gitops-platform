const http = require("http");

const port = process.env.PORT || 8080;
const appVersion = process.env.APP_VERSION || "1.0.0";
const appEnv = process.env.APP_ENV || "dev";

const server = http.createServer((req, res) => {
  res.setHeader("Content-Type", "application/json");

  if (req.url === "/" && req.method === "GET") {
    res.setHeader("Content-Type", "text/plain");
    res.writeHead(200);
    res.end("OpenShift GitOps Platform Running");
    return;
  }

  if (req.url === "/health" && req.method === "GET") {
    res.writeHead(200);
    res.end(JSON.stringify({ status: "UP", environment: appEnv }));
    return;
  }

  if (req.url === "/version" && req.method === "GET") {
    res.writeHead(200);
    res.end(JSON.stringify({ version: appVersion }));
    return;
  }

  res.writeHead(404);
  res.end(JSON.stringify({ error: "Not Found" }));
});

server.listen(port, "0.0.0.0", () => {
  console.log(`OpenShift GitOps app listening on port ${port}`);
});
