import { Cache, Db, User } from "./store";

// Cache-aside: reads fill the cache on a miss, writes invalidate it.
export class UserService {
  constructor(private db: Db, private cache: Cache) {}

  async getUser(id: string): Promise<User | undefined> {
    const cached = await this.cache.get(id);
    if (cached) return cached;

    const user = await this.db.get(id);
    if (user) await this.cache.set(id, user);
    return user;
  }

  async updateUser(user: User): Promise<void> {
    await this.db.put(user);
    await this.cache.delete(user.id);
  }
}
