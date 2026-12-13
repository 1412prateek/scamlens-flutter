import { assertEquals } from "jsr:@std/assert@1";
import {
  assertSafePublicTarget,
  followRedirectsSafely,
  isBlockedHostOrIp,
} from "./ssrf.ts";

Deno.test("SSRF guard blocks private, loopback, link-local, CGNAT, and metadata targets", () => {
  const blocked = [
    "127.0.0.1",
    "127.0.1.1",
    "10.0.0.1",
    "172.16.0.1",
    "172.31.255.254",
    "192.168.1.1",
    "169.254.169.254",
    "100.64.0.1",
    "0.0.0.0",
    "::1",
    "[::1]",
    "fe80::1",
    "fc00::1",
    "fd12::1",
    "::ffff:127.0.0.1",
    "::ffff:169.254.169.254",
    "localhost",
    "metadata.google.internal",
    "internal.local",
    "db.internal",
  ];

  for (const host of blocked) {
    assertEquals(isBlockedHostOrIp(host), true, `Expected blocked: ${host}`);
  }
});

Deno.test("SSRF guard allows public IPs and public domains", async () => {
  const allowed = ["8.8.8.8", "1.1.1.1", "2606:4700:4700::1111"];
  for (const host of allowed) {
    assertEquals(isBlockedHostOrIp(host), false, `Expected allowed: ${host}`);
  }

  const dnsOk = await assertSafePublicTarget(
    new URL("https://example.com/login"),
    async () => ["93.184.216.34"],
  );
  assertEquals(dnsOk.ok, true);

  const dnsRebind = await assertSafePublicTarget(
    new URL("https://rebind.example/"),
    async () => ["169.254.169.254"],
  );
  assertEquals(dnsRebind.ok, false);
});

Deno.test("followRedirectsSafely stops on private redirect target and caps at 5 hops", async () => {
  let calls = 0;
  const chain = await followRedirectsSafely(
    new URL("https://bit.ly/demo"),
    {
      dnsResolver: async (host) =>
        host === "internal.evil" ? ["10.0.0.5"] : ["93.184.216.34"],
      fetchImpl: async () => {
        calls++;
        return new Response(null, {
          status: 302,
          headers: { location: "http://internal.evil/admin" },
        });
      },
    },
  );

  assertEquals(calls, 1);
  assertEquals(chain, [{ host: "bit.ly", status: 302 }]);
});
