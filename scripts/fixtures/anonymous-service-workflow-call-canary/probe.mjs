import net from "node:net";

for (const name of [
  "GH_TOKEN", "GITHUB_TOKEN", "NODE_AUTH_TOKEN", "NPM_TOKEN",
  "ACTIONS_ID_TOKEN_REQUEST_TOKEN", "ACTIONS_RUNTIME_TOKEN",
]) {
  if (Object.hasOwn(process.env, name)) {
    throw new Error(`credential variable reached candidate: ${name}`);
  }
}

if (process.env.DB_HOST !== "127.0.0.1") {
  throw new Error("canary requires the configured loopback database endpoint");
}
const portText = process.env.DB_PORT ?? "";
const port = Number(portText);
if (!/^[123456789][0123456789]*$/.test(portText) || !Number.isSafeInteger(port) || port > 65535) {
  throw new Error("canary database port is invalid");
}

await new Promise((resolve, reject) => {
  const socket = net.createConnection({ host: "127.0.0.1", port });
  const fail = (message) => {
    socket.destroy();
    reject(new Error(message));
  };
  socket.once("error", () => fail("canary database endpoint is unreachable"));
  socket.setTimeout(5000, () => fail("canary database endpoint timed out"));
  socket.once("connect", () => {
    socket.setTimeout(0);
    socket.destroy();
    resolve();
  });
});

console.log("workflow-call-service-canary: endpoint reachable; token variables absent");
