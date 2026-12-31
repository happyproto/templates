import db from "happyview.db";
import type { RecordEnvelope } from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/community.lexicon.calendar.searchEvents";
import { EVENT } from "../../../../lib/templates/events/collections";
import { eventView } from "../../../../lib/templates/events/eventView";

function matching(field: string | undefined, input: Params, limit: number): Promise<{ records: RecordEnvelope[] }> {
  let query = db.records(EVENT).did(input.repository).limit(limit);
  if (field && input.query) {
    query = query.where(field, "ilike", `%${input.query}%`);
  }
  return query.run();
}

export default async function handle(input: Params, ctx: QueryCtx) {
  if (input.location?.length) {
    return { error: "SearchUnavailable", message: "this AppView doesn't filter events by location" };
  }
  const limit = input.limit ?? 10;
  const pages = input.query
    ? await Promise.all([matching("name", input, limit), matching("description", input, limit)])
    : [await matching(undefined, input, limit)];
  const seen = new Set<string>();
  const found: RecordEnvelope[] = [];
  for (const entry of pages.flatMap((page) => page.records)) {
    if (found.length < limit && !seen.has(entry.uri)) {
      seen.add(entry.uri);
      found.push(entry);
    }
  }
  return { results: await Promise.all(found.map((entry) => eventView(entry, ctx))) };
}
