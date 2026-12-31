# Standard.site publishing

Index [standard.site](https://standard.site) publications and documents, the long-form publishing format Leaflet, pckt.blog, and Offprint share, and give your app XRPCs to read and write them.

## What it installs

- **Network lexicons:** `site.standard.publication`, `.document`, `.graph.subscription`, `.graph.recommend`, `.theme.basic`, and `.theme.color`, tracked from their authority. Backfill is off by default for each; turning it on for documents indexes every standard.site document on the network.
- **Queries** (`at.happyproto.standardsite.*`): `listPublications`, `listDocuments` (by publication, account, or tag, newest published first), `searchDocuments` (title, description, and text), `listSubscriptions`, `listSubscribers` (with a count), and `getDocumentStats` (recommendations and subscribers). A single record is read with the built-in `?uri=` read.
- **Procedures** (`at.happyproto.standardsite.*`): `createPublication`, `updatePublication`, `deletePublication`, `createDocument`, `updateDocument`, `deleteDocument`, `createSubscription`, `deleteSubscription`, `createRecommendation`, and `deleteRecommendation`, which write to the caller's own repo. Each create checks the record against the network lexicon. Updates take `swapCid` and are refused if the record changed since. A document's `site` must be a publication in the caller's repo or an https URL.
- **Plugins:** `happyview-typescript`, `happyview-db`, and `happyview-record`, each 1.0.0 or later.

## Variables

- `STANDARD_SITE_SCOPE` (required, default `all`): which accounts the queries answer for, `all` or a comma-separated list of DIDs. Records from other accounts are still indexed; the lists leave them out, and the counts include them.
- `STANDARD_SITE_FEATURED` (optional): a publication at-uri that `listPublications` returns as `featured`.

## Client scopes

An API client whose users call the procedures should request `include:site.standard.authFull`.

## What your website adds

Standard.site asks a publication's website to prove it owns the publication: serve the publication's at-uri at `/.well-known/site.standard.publication`, and add `<link rel="site.standard.document" href="at://…">` to each document's page. HappyView serves the API, not your website, so the template doesn't do this.
