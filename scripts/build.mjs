// Build for Prisma Compute: the service is declared with a directory build over
// `src/` (copied verbatim), so there is nothing to bundle or emit. This script
// only verifies the shipped sources parse.
import { spawnSync } from "node:child_process";
import { readdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";

const srcDir = fileURLToPath(new URL("../src/", import.meta.url));

for (const file of readdirSync(srcDir)) {
  if (!file.endsWith(".mjs")) continue;
  const result = spawnSync(process.execPath, ["--check", path.join(srcDir, file)], {
    stdio: "inherit",
  });
  if (result.status !== 0) {
    process.exit(result.status ?? 1);
  }
}

console.log("[build] src/ verified — the app ships as its source directory.");
