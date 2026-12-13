import { createClient, type SupabaseClient } from "jsr:@supabase/supabase-js@2";

export interface AuthContext {
  userId: string;
  clientIp: string;
}

export function createServiceClient(): SupabaseClient {
  const url = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  if (!url || !serviceKey) {
    throw new Error("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY");
  }
  return createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export async function requireAnonOrUserAuth(
  req: Request,
): Promise<{ ok: true; auth: AuthContext } | { ok: false }> {
  const authHeader = req.headers.get("authorization") ?? "";
  if (!authHeader.toLowerCase().startsWith("bearer ")) {
    return { ok: false };
  }
  const token = authHeader.slice(7).trim();
  if (!token) return { ok: false };

  const url = Deno.env.get("SUPABASE_URL") ?? "";
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
  if (!url || !anonKey) return { ok: false };

  const client = createClient(url, anonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data, error } = await client.auth.getUser(token);
  if (error || !data.user) {
    return { ok: false };
  }

  const forwarded = req.headers.get("x-forwarded-for") ?? "";
  const clientIp = forwarded.split(",")[0].trim() || "unknown";

  return {
    ok: true,
    auth: {
      userId: data.user.id,
      clientIp,
    },
  };
}
