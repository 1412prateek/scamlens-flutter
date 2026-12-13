import { stripUrlQueryAndFragment } from "./redaction.ts";

const BLOCKED_HOSTNAMES = new Set([
  "localhost",
  "localhost.localdomain",
  "metadata.google.internal",
  "metadata.goog",
  "instance-data",
]);

function parseIpv4(ip: string): number[] | null {
  const parts = ip.split(".");
  if (parts.length !== 4) return null;
  const nums = parts.map((p) => (/^\d{1,3}$/.test(p) ? Number(p) : -1));
  if (nums.some((n) => n < 0 || n > 255)) return null;
  return nums;
}

export function isBlockedIpv4(ip: string): boolean {
  const octets = parseIpv4(ip);
  if (!octets) return false;
  const [a, b] = octets;

  // 0.0.0.0/8 ("this" network)
  if (a === 0) return true;
  // 10.0.0.0/8 (private)
  if (a === 10) return true;
  // 100.64.0.0/10 (CGNAT)
  if (a === 100 && b >= 64 && b <= 127) return true;
  // 127.0.0.0/8 (loopback)
  if (a === 127) return true;
  // 169.254.0.0/16 (link-local & cloud metadata 169.254.169.254)
  if (a === 169 && b === 254) return true;
  // 172.16.0.0/12 (private)
  if (a === 172 && b >= 16 && b <= 31) return true;
  // 192.0.0.0/24, 192.0.2.0/24
  if (a === 192 && b === 0) return true;
  // 192.168.0.0/16 (private)
  if (a === 192 && b === 168) return true;
  // 198.18.0.0/15 (benchmarking)
  if (a === 198 && (b === 18 || b === 19)) return true;
  // 224.0.0.0/4 (multicast) & 240.0.0.0/4 (reserved)
  if (a >= 224) return true;

  return false;
}

export function isBlockedIpv6(rawIp: string): boolean {
  const ip = rawIp.replace(/^\[|\]$/g, "").split("%")[0].toLowerCase();
  if (!ip.includes(":")) return false;

  if (ip === "::" || ip === "::1") return true;

  // IPv4-mapped IPv6 (e.g. ::ffff:127.0.0.1 or ::ffff:7f00:1)
  if (ip.startsWith("::ffff:")) {
    const rest = ip.slice(7);
    if (rest.includes(".")) {
      return isBlockedIpv4(rest);
    }
    const hexParts = rest.split(":");
    if (hexParts.length === 2) {
      const hi = Number.parseInt(hexParts[0], 16);
      const lo = Number.parseInt(hexParts[1], 16);
      if (!Number.isNaN(hi) && !Number.isNaN(lo)) {
        const ipv4 = `${(hi >> 8) & 0xff}.${hi & 0xff}.${(lo >> 8) & 0xff}.${lo & 0xff}`;
        return isBlockedIpv4(ipv4);
      }
    }
    return true;
  }

  // Unique local fc00::/7 (fc.. / fd..)
  if (ip.startsWith("fc") || ip.startsWith("fd")) return true;
  // Link-local fe80::/10 (fe80..febf)
  if (/^fe[89ab][0-9a-f]:/.test(ip)) return true;
  // Multicast ff00::/8
  if (ip.startsWith("ff")) return true;

  return false;
}

export function isBlockedHostOrIp(hostname: string): boolean {
  const host = hostname.replace(/^\[|\]$/g, "").toLowerCase();
  if (!host) return true;
  if (BLOCKED_HOSTNAMES.has(host)) return true;
  if (host.endsWith(".local") || host.endsWith(".internal") || host.endsWith(".localhost")) {
    return true;
  }
  if (parseIpv4(host) !== null) return isBlockedIpv4(host);
  if (host.includes(":")) return isBlockedIpv6(host);
  return false;
}

export type DnsResolver = (hostname: string) => Promise<string[]>;

export async function defaultDnsResolver(hostname: string): Promise<string[]> {
  const ips: string[] = [];
  try {
    const a = await Deno.resolveDns(hostname, "A");
    ips.push(...a);
  } catch {
    // Ignore missing A record.
  }
  try {
    const aaaa = await Deno.resolveDns(hostname, "AAAA");
    ips.push(...aaaa);
  } catch {
    // Ignore missing AAAA record.
  }
  return ips;
}

export async function assertSafePublicTarget(
  url: URL,
  dnsResolver: DnsResolver = defaultDnsResolver,
): Promise<{ ok: true } | { ok: false; reason: string }> {
  if (url.protocol !== "http:" && url.protocol !== "https:") {
    return { ok: false, reason: "blocked_scheme" };
  }
  if (isBlockedHostOrIp(url.hostname)) {
    return { ok: false, reason: "blocked_host_or_ip" };
  }

  const hostBare = url.hostname.replace(/^\[|\]$/g, "");
  if (parseIpv4(hostBare) !== null || hostBare.includes(":")) {
    return { ok: true };
  }

  const resolved = await dnsResolver(hostBare);
  if (resolved.length === 0) {
    return { ok: false, reason: "dns_unresolved" };
  }
  for (const ip of resolved) {
    if (isBlockedIpv4(ip) || isBlockedIpv6(ip)) {
      return { ok: false, reason: "blocked_resolved_ip" };
    }
  }
  return { ok: true };
}

export interface RedirectHop {
  host: string;
  status: number;
}

const MAX_HOPS = 5;
const HOP_TIMEOUT_MS = 3000;
const MAX_BODY_BYTES = 256 * 1024;

export async function followRedirectsSafely(
  initialUrl: URL,
  opts: {
    dnsResolver?: DnsResolver;
    fetchImpl?: typeof fetch;
  } = {},
): Promise<RedirectHop[]> {
  const dnsResolver = opts.dnsResolver ?? defaultDnsResolver;
  const fetchImpl = opts.fetchImpl ?? fetch;
  const chain: RedirectHop[] = [];
  let current: URL = initialUrl;

  for (let hop = 0; hop < MAX_HOPS; hop++) {
    const safety = await assertSafePublicTarget(current, dnsResolver);
    if (!safety.ok) break;

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), HOP_TIMEOUT_MS);

    try {
      let res = await fetchImpl(current.toString(), {
        method: "HEAD",
        redirect: "manual",
        signal: controller.signal,
      });

      if (res.status === 405 || res.status === 501) {
        await res.body?.cancel();
        res = await fetchImpl(current.toString(), {
          method: "GET",
          redirect: "manual",
          signal: controller.signal,
        });
      }

      // Enforce 256 KB cap if a body is present and cancel stream.
      const lenHeader = res.headers.get("content-length");
      if (lenHeader && Number(lenHeader) > MAX_BODY_BYTES) {
        await res.body?.cancel();
        chain.push({ host: current.hostname, status: res.status });
        break;
      }
      await res.body?.cancel();

      chain.push({ host: current.hostname, status: res.status });

      if (res.status >= 300 && res.status < 400) {
        const location = res.headers.get("location");
        if (!location) break;
        const resolved = new URL(location, current);
        const stripped = stripUrlQueryAndFragment(resolved.toString());
        if (!stripped) break;
        current = stripped;
        continue;
      }
      break;
    } catch {
      break;
    } finally {
      clearTimeout(timer);
    }
  }

  return chain;
}
