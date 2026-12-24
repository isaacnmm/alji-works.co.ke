export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname.startsWith("/pos")) {
      const auth = request.headers.get("Authorization") || "";
      const expected = "Basic " + btoa("admin:alji2027");
      if (auth !== expected) {
        return new Response("Alji Works POS — Authentication Required", {
          status: 401,
          headers: { "WWW-Authenticate": 'Basic realm="Alji Works POS"' }
        });
      }
    }
    return env.ASSETS.fetch(request);
  }
};