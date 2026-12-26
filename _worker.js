export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const isProtected = url.pathname.startsWith("/pos") || url.pathname.startsWith("/api/pos");
    if (isProtected) {
      const auth = request.headers.get("Authorization") || "";
      if (auth !== "Basic " + btoa("admin:alji2027")) {
        return new Response("Aljiworks Limited POS — Authentication Required", {
          status: 401,
          headers: { "WWW-Authenticate": 'Basic realm="Aljiworks Limited POS"' }
        });
      }
    }
    if (url.pathname === "/api/pos") {
      if (!env.POS_KV) {
        return new Response(JSON.stringify({ ok: true, cloud: false, records: [] }), { headers: { "Content-Type": "application/json" } });
      }
      if (request.method === "GET") {
        const raw = await env.POS_KV.get("sales_log");
        return new Response(JSON.stringify({ ok: true, cloud: true, records: raw ? JSON.parse(raw) : [] }), { headers: { "Content-Type": "application/json" } });
      }
      if (request.method === "POST") {
        const body = await request.json();
        const raw = await env.POS_KV.get("sales_log");
        const list = raw ? JSON.parse(raw) : [];
        const idx = list.findIndex(x => x.refNo === body.refNo);
        if (idx >= 0) list[idx] = body; else list.unshift(body);
        if (list.length > 500) list.length = 500;
        await env.POS_KV.put("sales_log", JSON.stringify(list));
        return new Response(JSON.stringify({ ok: true, cloud: true, count: list.length }), { headers: { "Content-Type": "application/json" } });
      }
    }
    return env.ASSETS.fetch(request);
  }
};