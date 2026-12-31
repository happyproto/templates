# Bookmarks

Index the [lexicon.community](https://lexicon.community) bookmark records your users make, and give your app XRPCs to list and change them.

## What it installs

- **Network lexicon:** `community.lexicon.bookmarks.bookmark`, tracked from its authority. Backfill is off by default; turn it on to index the bookmarks already on the network.
- **Queries:** `community.lexicon.bookmarks.getActorBookmarks`, the family's own query: the caller's bookmarks, newest first. `tags` keeps the bookmarks that carry every tag given. An anonymous call gets `401`. The template carries the published lexicon, unchanged, because HappyView runs scripts only beside lexicons in the project.
- **Procedures:** `at.happyproto.bookmarks.createBookmark`, `updateBookmark`, and `deleteBookmark`, which write to the caller's own repo. `updateBookmark` takes `swapCid` and is refused if the bookmark changed since.
- **Plugins:** `happyview-typescript`, `happyview-db`, and `happyview-record`, each 1.0.0 or later.

## Client scopes

An API client whose users call the procedures should request `include:community.lexicon.bookmarks.authManageBookmarks`.
