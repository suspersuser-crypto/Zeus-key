// @ts-check
import { appRoot } from "@prisma/composer";
import { rawPostgres, variable } from "@prisma/composer-prisma-cloud";
import zeusDbService from "./src/service.mjs";

export default appRoot("zeus-db", ({ provision }) => {
  const db = provision(rawPostgres({ name: "db" }));
  const adminKey = provision(variable.secret({ name: "ADMIN_KEY" })); // Token clients present to /check to skip key validation.
  const adminPassword = provision(variable.secret({ name: "ADMIN_PASSWORD" })); // Password for the admin panel login.
  provision(zeusDbService, {
    id: "zeusdb",
    deps: { db },
    input: { adminKey, adminPassword },
  });
});
