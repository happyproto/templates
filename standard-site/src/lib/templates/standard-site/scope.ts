import type { QueryCtx } from "happyview:ctx";

export function scope(ctx: QueryCtx): Set<string> | null {
  const raw = ctx.env?.STANDARD_SITE_SCOPE;
  if (typeof raw !== "string" || raw === "" || raw === "all") {
    return null;
  }
  return new Set(raw.split(/[\s,]+/).filter((did) => did !== ""));
}
