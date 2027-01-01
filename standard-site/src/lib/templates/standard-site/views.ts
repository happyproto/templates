import type { RecordEnvelope } from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import { inScope } from "./inScope";
import { scope } from "./scope";
import { view } from "./view";

export function views(
  entries: RecordEnvelope[],
  ctx: QueryCtx,
  keep: (entry: RecordEnvelope) => boolean = () => true,
) {
  const allowed = scope(ctx);
  return entries.filter((entry) => inScope(allowed, entry.did) && keep(entry)).map(view);
}
