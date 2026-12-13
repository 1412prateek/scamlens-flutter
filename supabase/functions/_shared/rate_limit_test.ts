import { assertEquals } from "jsr:@std/assert@1";
import { checkRateLimit } from "./rate_limit.ts";

Deno.test("checkRateLimit enforces per-user and global daily caps", async () => {
  const counts = new Map<string, number>();
  const mockClient = {
    bumpUsage: async (userId: string, fn: string, limit: number) => {
      const key = `${userId}:${fn}`;
      const next = (counts.get(key) ?? 0) + 1;
      counts.set(key, next);
      return next <= limit;
    },
  };

  const r1 = await checkRateLimit(mockClient, {
    userId: "user-1",
    functionName: "explain",
    userDailyLimit: 2,
    globalDailyCap: 3,
  });
  const r2 = await checkRateLimit(mockClient, {
    userId: "user-1",
    functionName: "explain",
    userDailyLimit: 2,
    globalDailyCap: 3,
  });
  const r3 = await checkRateLimit(mockClient, {
    userId: "user-1",
    functionName: "explain",
    userDailyLimit: 2,
    globalDailyCap: 3,
  });

  assertEquals(r1.allowed, true);
  assertEquals(r2.allowed, true);
  assertEquals(r3.allowed, false);
  assertEquals(r3.reason, "user_limit");

  // Different user hits global cap (already 2 global hits from user-1)
  const r4 = await checkRateLimit(mockClient, {
    userId: "user-2",
    functionName: "explain",
    userDailyLimit: 2,
    globalDailyCap: 3,
  });
  const r5 = await checkRateLimit(mockClient, {
    userId: "user-2",
    functionName: "explain",
    userDailyLimit: 2,
    globalDailyCap: 3,
  });
  assertEquals(r4.allowed, true);
  assertEquals(r5.allowed, false);
  assertEquals(r5.reason, "global_limit");
});
