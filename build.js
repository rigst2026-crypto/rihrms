// Writes config.js from environment variables (Netlify) or a local .env file.
const fs = require("fs");
if (fs.existsSync(".env")) {
  for (const line of fs.readFileSync(".env", "utf8").split(/\r?\n/)) {
    const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.*?)\s*$/);
    if (m && !process.env[m[1]]) process.env[m[1]] = m[2].replace(/^["']|["']$/g, "");
  }
}
const url = process.env.SUPABASE_URL;
const key = process.env.SUPABASE_ANON_KEY;
if (!url || !key) {
  console.warn("Missing SUPABASE_URL or SUPABASE_ANON_KEY (set in Netlify or in a .env file).");
  process.exit(0); // not fatal: index.html has built-in defaults
}
fs.writeFileSync("config.js", `window.APP_CONFIG = ${JSON.stringify({ SUPABASE_URL: url, SUPABASE_ANON_KEY: key })};\n`);
console.log("config.js written");
