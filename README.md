# Templates

Installable AppView templates for [HappyView](https://github.com/gamesgamesgamesgamesgames/happyview): versioned project fragments (lexicons, scripts, and the `happyview.toml` settings for them) that an instance installs, upgrades, and removes.

| Template | What it gives an app |
| --- | --- |
| [`bookmarks`](bookmarks) | lexicon.community bookmarks: list, create, update, and delete |
| [`standard-site`](standard-site) | standard.site publications, documents, subscriptions, and recommendations |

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
tests/            its tests, laid over src/ when they run; never installed
README.md
```

A template's own queries and procedures are under `dev.happyview.<template>.*`. Shared modules live in `src/lib/templates/<id>/`.

## Checking your changes

```sh
scripts/fetch-tools.sh   # HappyView and the plugins, into .tools/ (needs gh)
scripts/check.sh         # check, test, and install every template
```

CI runs the same two scripts.
