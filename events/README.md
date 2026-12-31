# Events and RSVPs

Index the [lexicon.community](https://lexicon.community) calendar events and RSVPs your users make, the format Smoke Signal uses, and give your app the family's own queries plus XRPCs to write them.

## What it installs

- **Network lexicons:** `community.lexicon.calendar.event` and `.rsvp`, tracked from their authority. Backfill is off by default for each; turn it on for RSVPs to count the answers made before install.
- **Queries:** the family's own `community.lexicon.calendar.getEvent`, `getRSVP`, and `searchEvents`. An event comes back with its record, its `url`, and how many RSVPs say going, interested, and not going. `searchEvents` matches `query` against the name and then the description, and filters by `repository`; it answers `SearchUnavailable` to a `location` filter. The template carries the published lexicons, unchanged, because HappyView runs scripts only beside lexicons in the project.
- **Procedures** (`at.happyproto.events.*`): `createEvent`, `updateEvent`, `deleteEvent`, `createRSVP`, `updateRSVP`, and `deleteRSVP`, which write to the caller's own repo. `createEvent` checks the record against the network lexicon. `createRSVP` takes an indexed event and a status, and is refused if the caller has already answered that event. Updates take `swapCid` and are refused if the record changed since.
- **Plugins:** `happyview-typescript`, `happyview-db`, and `happyview-record`, each 1.0.0 or later.

## Variables

- `EVENTS_URL` (required, default `https://smokesignal.events/{did}/{rkey}`): the web page for an event, returned as its `url`. `{did}` and `{rkey}` stand for the event's repo and record key.

## Client scopes

An API client whose users call the procedures should request `include:community.lexicon.calendar.authFull`.
