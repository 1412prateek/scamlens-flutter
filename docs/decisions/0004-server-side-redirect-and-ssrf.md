# ADR 0004: Server-Side Redirect Following & SSRF Hardening

## Context
Scammers hide malicious destinations behind URL shorteners (`bit.ly`, `cutt.ly`) and multi-hop redirects. Fetching suspicious URLs from the user's Android device would leak the user's IP/device metadata and expose the device to malicious payloads or Drive-by downloads.

## Decision
Perform all redirect following exclusively inside the `reputation-lookup` Supabase Edge Function (`supabase/functions/_shared/ssrf.ts`), never on the client device, with strict SSRF controls:
- Only `http:` / `https:` schemes without `@` userinfo.
- Resolve DNS (`A` and `AAAA`) and block all private, loopback, link-local, CGNAT (`100.64.0.0/10`), multicast, reserved, IPv4-mapped IPv6, and cloud metadata IPs (`169.254.169.254`, `metadata.google.internal`, `*.local`, `*.internal`).
- Use `redirect: "manual"` with max 5 hops, 3 s timeout per hop, 256 KB size cap, `HEAD` first (fallback to `GET` on `405`/`501`), no cookies, and no JS execution.

## Consequences
- **Pros:**
  - User device never touches untrusted servers.
  - Cloud metadata and internal Supabase/Deno network services are protected against SSRF.
- **Cons:**
  - Shorteners that rely on client-side JavaScript redirects (`window.location`) will not resolve beyond the initial HTTP hop.
  - Adds up to ~3–5 s latency on slow redirect chains (mitigated by 3 s/hop timeout and client 4 s overall timeout).
