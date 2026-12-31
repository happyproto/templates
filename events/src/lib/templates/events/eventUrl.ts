import type { QueryCtx } from "happyview:ctx";

const DEFAULT = "https://smokesignal.events/{did}/{rkey}";

export function eventUrl(did: string, rkey: string, ctx: QueryCtx): string {
  const pattern = ctx.env?.EVENTS_URL || DEFAULT;
  return pattern.replaceAll("{did}", did).replaceAll("{rkey}", rkey);
}
