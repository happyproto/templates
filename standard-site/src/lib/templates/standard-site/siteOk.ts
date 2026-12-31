import type { RecordEnvelope } from "happyview.db";
import { PUBLICATION } from "./collections";
import { parseUri } from "./parseUri";

export function siteOk(entry: RecordEnvelope): boolean {
  const site = parseUri((entry.record as { site?: unknown } | null)?.site);
  return site === null || (site.did === entry.did && site.collection === PUBLICATION);
}
