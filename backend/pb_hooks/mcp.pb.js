/// <reference path="../pb_data/types.d.ts" />

// MCP-Server für Claude und andere Assistenten, siehe docs/API.md.
routerAdd("POST", "/api/mcp", (e) => {
  const auth = require(`${__hooks}/lib/auth.js`);
  const mcp = require(`${__hooks}/lib/mcp.js`);
  if (!auth.isAllowed(e)) {
    e.response.header().set("WWW-Authenticate", "Bearer");
    throw new UnauthorizedError("API key required (Authorization: Bearer …).");
  }
  // Ohne Zugriffsschutz dürfen fremde Webseiten im Browser nicht mitreden.
  const origin = e.request.header.get("Origin");
  const host = (s) => s.replace(/^https?:\/\//, "").replace(/:\d+$/, ""); // Nginx reicht den Port nicht durch
  if (origin && !auth.isProtected() && host(origin) !== host(e.request.host)) {
    throw new ForbiddenError("Origin not allowed.");
  }
  const version = e.request.header.get("MCP-Protocol-Version");
  if (version && !mcp.VERSIONS.includes(version)) throw new BadRequestError("Unsupported MCP-Protocol-Version.");
  const out = mcp.respond(e.app, toString(e.request.body));
  return out.json ? e.json(out.status, out.json) : e.noContent(out.status);
}, $apis.bodyLimit(8 * 1024 * 1024));

// Kein Server-Stream und keine Sitzungen: Die Spezifikation sieht dafür 405 vor.
for (const method of ["GET", "DELETE"]) {
  routerAdd(method, "/api/mcp", (e) => {
    e.response.header().set("Allow", "POST");
    return e.json(405, { status: 405, message: "Use POST.", data: {} });
  });
}
