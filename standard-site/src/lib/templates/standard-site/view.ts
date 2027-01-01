import type { RecordEnvelope } from "happyview.db";

export function view(entry: RecordEnvelope) {
  return { uri: entry.uri, cid: entry.cid, did: entry.did, record: entry.record };
}
