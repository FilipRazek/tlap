// Fake remote stores. Every call waits a random network delay, then touches
// the underlying Map. The Map access itself is synchronous, so each call
// takes effect atomically at one instant: right when its delay ends.

export interface User {
  id: string;
  name: string;
}

const network = () =>
  new Promise<void>((resolve) => setTimeout(resolve, Math.random() * 5));

export class Db {
  private rows = new Map<string, User>();

  async get(id: string): Promise<User | undefined> {
    await network();
    return this.rows.get(id);
  }

  async put(user: User): Promise<void> {
    await network();
    this.rows.set(user.id, { ...user });
  }

  // For tests only: read without delay.
  peek(id: string): User | undefined {
    return this.rows.get(id);
  }
}

export class Cache {
  private entries = new Map<string, User>();

  async get(id: string): Promise<User | undefined> {
    await network();
    return this.entries.get(id);
  }

  async set(id: string, user: User): Promise<void> {
    await network();
    this.entries.set(id, { ...user });
  }

  async delete(id: string): Promise<void> {
    await network();
    this.entries.delete(id);
  }

  // For tests only: read without delay.
  peek(id: string): User | undefined {
    return this.entries.get(id);
  }
}
