import { Cache, Db } from "./store";
import { UserService } from "./userService";

// Run getUser and updateUser concurrently, many times. After both finish,
// the cache should be empty or agree with the database.
async function trial(): Promise<string | null> {
  const db = new Db();
  const cache = new Cache();
  const svc = new UserService(db, cache);
  await db.put({ id: "u1", name: "v1" });

  await Promise.all([
    svc.getUser("u1"),
    svc.updateUser({ id: "u1", name: "v2" }),
  ]);

  const inDb = db.peek("u1")?.name;
  const inCache = cache.peek("u1")?.name;
  if (inCache !== undefined && inCache !== inDb) {
    return `db=${inDb} cache=${inCache}`;
  }
  return null;
}

async function main() {
  const trials = 1000;
  let stale = 0;
  let example = "";
  for (let i = 0; i < trials; i++) {
    const bad = await trial();
    if (bad) {
      stale++;
      example ||= bad;
    }
  }
  console.log(`${stale}/${trials} runs ended with a stale cache`);
  if (example) console.log(`e.g. ${example}`);
}

main();
