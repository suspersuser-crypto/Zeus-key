// @ts-check
import node from "@prisma/composer/node";
import { compute, rawPostgres } from "@prisma/composer-prisma-cloud";
import { type } from "arktype";
import { secretString } from "@prisma/composer/arktype";

const inputSchema = type({
  adminKey: secretString(),
  adminPassword: secretString(),
});

export default compute({
  name: "zeus-db",
  deps: { db: rawPostgres() },
  input: inputSchema,
  build: node({
    module: import.meta.url,
    dir: ".",
    entry: "server.mjs",
    dependencies: "external",
  }),
});
