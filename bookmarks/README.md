# Bookmarks

Index the [lexicon.community](https://lexicon.community) bookmark records your users make, and give your app XRPCs to list and change them.

## What it installs

- **Network lexicon:** `community.lexicon.bookmarks.bookmark`, tracked from its authority. Backfill is off by default; turn it on to index the bookmarks already on the network.
- **Queries:** `at.happyproto.bookmarks.listBookmarks`: an account's bookmarks, newest first, with an optional `tag`. Without `actor`, the caller's.
- **Procedures:** `at.happyproto.bookmarks.createBookmark`, `updateBookmark`, and `deleteBookmark`, which write to the caller's own repo. `updateBookmark` takes `swapCid` and is refused if the bookmark changed since.
- **Plugins:** `happyview-typescript`, `happyview-db`, and `happyview-record`, each 1.0.0 or later.

## Client scopes

An API client whose users call the procedures should request `include:community.lexicon.bookmarks.authManageBookmarks`.
