import db from "happyview.db";
import type { RecordEnvelope } from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Record as Event } from "happyview:lexicons/community.lexicon.calendar.event";
import type { Output } from "happyview:lexicons/community.lexicon.calendar.getEvent";
import { RSVP } from "./collections";
import { eventUrl } from "./eventUrl";

export type EventView = Output & { uri: string; cid: string | null; did: string; record: Event };

function countRsvps(uri: string, status: string): Promise<number> {
  return db.records(RSVP).where("subject.uri", "=", uri).where("status", "=", `${RSVP}#${status}`).count();
}

export async function eventView(entry: RecordEnvelope, ctx: QueryCtx): Promise<EventView> {
  const [countGoing, countInterested, countNotGoing] = await Promise.all([
    countRsvps(entry.uri, "going"),
    countRsvps(entry.uri, "interested"),
    countRsvps(entry.uri, "notgoing"),
  ]);
  return {
    uri: entry.uri,
    cid: entry.cid,
    did: entry.did,
    record: entry.record as Event,
    url: eventUrl(entry.did, entry.rkey, ctx),
    countGoing,
    countInterested,
    countNotGoing,
  };
}
