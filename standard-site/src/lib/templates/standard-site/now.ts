import time from "internal.time";

export function now(): string {
  return time.to_iso8601(time.now());
}
