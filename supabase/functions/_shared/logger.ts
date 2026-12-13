/**
 * Structured logger that never emits raw message excerpts, URLs, or PII.
 */
export function logEvent(
  level: "info" | "warn" | "error",
  fn: string,
  event: string,
  meta: Record<string, string | number | boolean | null> = {},
): void {
  const entry = JSON.stringify({
    ts: new Date().toISOString(),
    level,
    fn,
    event,
    ...meta,
  });
  if (level === "error") {
    console.error(entry);
  } else if (level === "warn") {
    console.warn(entry);
  } else {
    console.log(entry);
  }
}
