// A fake remote store: each call waits a random network delay, then
// reads or writes in one atomic step.
const network = () => new Promise((r) => setTimeout(r, Math.random() * 5));

class Store {
  value: string | undefined;
  async get() { await network(); return this.value; }
  async set(v: string | undefined) { await network(); this.value = v; }
}

const db = new Store();
const cache = new Store();

// ---- The two methods ------------------------------------------------------

async function getUser() {
  const cached = await cache.get();
  if (cached) return cached;
  const user = await db.get();
  await cache.set(user);
  return user;
}

async function updateUser(user: string) {
  await db.set(user);
  await cache.set(undefined); // invalidate
}

// ---- Run both concurrently, many times -------------------------------------

async function main() {
  let stale = 0;
  for (let i = 0; i < 1000; i++) {
    db.value = "v1";
    cache.value = undefined;
    await Promise.all([getUser(), updateUser("v2")]);
    if (cache.value !== undefined && cache.value !== db.value) stale++;
  }
  console.log(`${stale}/1000 runs ended with a stale cache`);
}

main();
