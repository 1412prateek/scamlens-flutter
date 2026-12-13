export interface UsageClient {
  bumpUsage(userId: string, fn: string, limit: number): Promise<boolean>;
}

/**
 * Checks per-user and global daily rate limits via `bump_usage`.
 */
export async function checkRateLimit(
  client: UsageClient,
  params: {
    userId: string;
    functionName: string;
    userDailyLimit: number;
    globalDailyCap?: number;
  },
): Promise<{ allowed: boolean; reason?: "user_limit" | "global_limit" }> {
  const userOk = await client.bumpUsage(
    params.userId,
    params.functionName,
    params.userDailyLimit,
  );
  if (!userOk) {
    return { allowed: false, reason: "user_limit" };
  }

  if (params.globalDailyCap && params.globalDailyCap > 0) {
    const globalUserUuid = "00000000-0000-0000-0000-000000000000";
    const globalOk = await client.bumpUsage(
      globalUserUuid,
      `${params.functionName}:global`,
      params.globalDailyCap,
    );
    if (!globalOk) {
      return { allowed: false, reason: "global_limit" };
    }
  }

  return { allowed: true };
}
