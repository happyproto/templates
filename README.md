# Templates

Installable AppView templates for [HappyView](https://github.com/gamesgamesgamesgamesgames/happyview): versioned project fragments (lexicons, scripts, and the `happyview.toml` settings for them) that an instance installs, upgrades, and removes.

| Template | What it gives an app |
| --- | --- |
| [`bookmarks`](bookmarks) | lexicon.community bookmarks: list, create, update, and delete |
| [`standard-site`](standard-site) | standard.site publications, documents, subscriptions, and recommendations |
| [`events`](events) | lexicon.community calendar events and RSVPs: the family's queries, with RSVP counts, and writes |

## Installing one

Into a local project:

```sh
happyview template add . https://…/bookmarks-0.1.0.tar.gz
```

Or on an instance, through the admin API (`POST /admin/templates/preview`, then `POST /admin/templates`). See the [Templates reference](https://happyview.dev/docs/reference/admin/templates).

## Layout

Each directory is one template:

```text
template.toml     the manifest: id, version, HappyView requirement, plugins, variables
happyview.toml    the settings it adds to a project
src/              the files it installs
README.md
```

Scripts are TypeScript, run by the `happyview-typescript` interpreter. Where a lexicon family publishes its own queries and procedures, a template implements those. Its other queries and procedures are under `at.happyproto.<template>.*`, named verb then noun (`createSubscription`, not `subscribe`). Shared code lives in `src/lib/templates/<id>/`, one function to a file, imported where it's used.

## Checking your changes

```sh
scripts/fetch-tools.sh   # HappyView and the plugins, into .tools/ (needs gh)
scripts/check.sh         # check every template, then add and remove each in a scratch project
```

CI runs the same two scripts.

## Releasing

A merge to `main`, `beta`, or `alpha` publishes each template whose `template.toml` version isn't in the [registry](https://registry.happyproto.at) yet, to the `latest`, `beta`, or `alpha` track, with `hpy registry template publish`. A version the registry already has is skipped, so to release a template, bump its version. Pull requests and other branches never publish.

Each template's `hpy.toml` holds what the registry shows beside it: description, kind, keywords, authors, and a security contact. HappyView leaves the file out of the package.
