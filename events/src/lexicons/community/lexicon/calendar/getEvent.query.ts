import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/community.lexicon.calendar.getEvent";
import { EVENT } from "../../../../lib/templates/events/collections";
import { eventView } from "../../../../lib/templates/events/eventView";

export default async function handle(input: Params, ctx: QueryCtx) {
  const uri = `at://${input.repository}/${EVENT}/${input.recordKey}`;
  const event = await db.get(uri);
  if (!event) {
    return { error: "NotFound", message: `${uri} is not an indexed event` };
  }
  return eventView(event, ctx);
}
