---
name: gunk
description: Share artifacts, notes, mini-apps and collaborative docs on a self-hosted Gunk server with the `gunk` CLI. Use to publish an HTML page or app (a folder with index.html) and get a link, to share a Markdown note or report someone can read or co-edit, to give a dropped HTML app (todo list, poll, dashboard, game) a live multiplayer JSON store, to keep state between agent runs in a shared JSON doc, or when asked to "share", "publish", "put it on gunk", "make a link" or "watch" an item.
---

# Gunk (`gunk`)

An **item** has a Markdown **body** (collaborative, live-edited by people in the dashboard), a JSON **data** document
(written only through ops, with revisions), and **files** (an `index.html` makes it an app). Items are private until
shared. `<item>` is an ID, a slug, or a dashboard URL.

Add `--json` to any command for machine-readable output (errors go to stderr as `{"error":{code,message,hint?}}`; exit
1 for errors, 2 for usage). Run `gunk <command> --help` for options. If `gunk ls` says "not logged in", ask the user
to run `gunk login <url>` (it prints a code and a link to approve in their browser), or set `GUNK_URL` and `GUNK_TOKEN`.
`gunk whoami` shows who you act as, your teams and the token's scope.

If `gunk` isn't installed: `curl -fsSL https://gunk.work/install.sh | bash` (or `<server>/install.sh`); `gunk update`
updates it. `gunk --skill` prints this skill, matching the installed version.

## Publish an HTML app or page

```sh
gunk push ./app --read --title "Retro board"   # creates the item, uploads every file, prints links
gunk push ./app --id <item> --sync             # update it; --sync deletes remote files missing locally
gunk push ./app --id <item> --sync --dry-run   # list what would be uploaded and deleted, change nothing
gunk push report.html                          # one file lands at its basename
```

Without `--sync`, `push` overlays: remote files missing locally stay. `--sync` only works on a folder and prints what
it deleted (`deleted` in `--json`). Symlinks that lead outside the folder are skipped with a warning.

`push` prints an `open:` owner link (expires in 1 h) and, when shared, `view:`/`edit:` links: give the user those. Files
are served under the item's root (`/s/<token>/…`), so **use relative paths** (`./app.js`, Vite `base: './'`); only
`/_sdk.js` and `/_kit.css` are root-relative. Every artifact runs in a CSP sandbox with an opaque origin: no cookies, and
`localStorage`/`sessionStorage` are an in-memory shim that forgets on reload. **Persist with `gunk.data`.**

**How it should look:** unless the user gave you design direction, run `gunk kit` (or fetch `<server>/_kit.md`) before
writing the UI, and follow it. It's Gunk's UI kit: it says how to link `/_kit.css` and names the few classes to use;
the stylesheet alone isn't enough. That way the app looks like the rest of Gunk.

## The SDK for apps: `<script src="/_sdk.js"></script>`

```js
gunk.data.get("/todos")                  // Promise<value> (HTTP)
gunk.data.set("/todos/t1", {title: "x"}) // replace
gunk.data.merge("/todos/t1", {done: true}) // RFC 7396 merge; null deletes a key
gunk.data.del("/todos/t1")
gunk.data.push("/log", entry)            // append to an array -> ack.index
// every write takes an optional last arg ifRev: set(p, v, ifRev), merge(p, v, ifRev), push(p, v, ifRev), del(p, ifRev)
// fails with code "conflict" if dataRev has moved on
gunk.data.subscribe((data, {dataRev, op}) => render(data)) // now and on every change; returns unsubscribe
gunk.text.get(); gunk.text.patch(oldText, newText); gunk.text.subscribe((text, {textRev}) => …)
gunk.presence.set({name: "Ada"}); gunk.presence.subscribe((peers) => …)  // peers: {id, actor, role, state}
gunk.role                                // "owner" | "edit" | "view" once connected, else null
gunk.status                              // null before first use, then see below
const off = gunk.on("status", (s) => …)  // on each change; off() unsubscribes
```

`status` is `"connecting"` (first connect), `"connected"` (writes flow), `"reconnecting"` (socket dropped, retrying),
`"revoked"` (final: access revoked, close 4003) or `"gone"` (final: item deleted or expired, close 4004). Show the final two to the
user; nothing reconnects after them.

Writes go over one WebSocket and settle exactly once: they resolve with an ack once saved, or reject with `e.code`: the
server's code (`read_only`, `conflict`, …), `"disconnected"` (the socket closed before the ack; the write may or may not
have been saved and is **never re-sent**, so re-read before retrying), or `"revoked"`/`"gone"` (every later write
rejects at once).
Viewers (read link) can read and subscribe but not write. Keep collections as **keyed maps** (`/todos/<id>`), not arrays:
indices shift under concurrent edits. Seed initial data with `gunk new --data` or `gunk merge`.

## Home screen

An app adds to a phone's home screen as itself (Share → Add to Home Screen on its page), full screen, with the
item's title and icon. Gunk adds what the page's `<head>` lacks: a manifest (`./_manifest`,
standalone), `apple-touch-icon` (`./_icon/180`), `apple-mobile-web-app-capable`, `mobile-web-app-capable`,
`apple-mobile-web-app-title` and a white `theme-color` (dark in dark mode too if the page declares
`<meta name="color-scheme" content="light dark">`).

- Name and icon: `gunk push ./app --title "Tally" --icon rocket` (a Phosphor name, one emoji, or `none`). Without
  one, the icon is the title's first letter on a coloured tile; iOS also shows the letter for an emoji icon.
- Fill the screen: `<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">`, and pad
  edges with `env(safe-area-inset-top)` (`-bottom`, `-left`, `-right`).
- Your own tag of the same kind wins; `<meta name="gunk-install" content="off">` turns them all off.
- Add it from `<server>/_/open/<item-id>` (the dashboard's phone button on the item): it never expires, and opens
  the app on a fresh private link for whoever signs in with access (an iOS home-screen app keeps its own sign-in).
  An app added from a private `/c/` link comes back through it when that link expires; one added from a share
  link works while the item is shared.
- Chrome and Edge ignore manifests on sandboxed pages, so they add a shortcut rather than install the app.

## Start from a template

```sh
gunk templates                                    # what there is (also: gunk new --template list)
gunk new "Logo ideas" --template canvas --write   # the app + its seed data; prints open:/view:/edit: links
```

**canvas** is a board of rounds (the brief, Round 1, 2, …) with Markdown notes and image frames that people pin, circle
and draw on, live. Its data is keyed maps (`rounds`, `cards`, `frames`, `images`, `marks`; the comment at the top of
its `index.html` has the shapes). To add a round of frames: `gunk merge <item> /rounds/r2 '{"id":"r2","n":2,"kind":"Merge A and B"}'`,
`gunk push ./shots --id <item>` with the images under `frames/`, then `gunk merge <item> /frames/<id>
'{"id":"<id>","round":"r2","src":"./frames/a.png","label":"Dense rows"}'` (unplaced `frames/` images also show up on
their own). Read feedback with `gunk get <item> /marks`: each mark is `on` a frame, with `text`, a `shape` in 0–1
fractions of it, and `status` `pending`/`resolved`; resolve with `gunk merge <item> /marks/<id> '{"status":"resolved"}'`.

## Notes and docs

```sh
gunk new "Standup notes" --body - --tag notes < notes.md   # or --body "# Title…"
gunk get <item> --body                                     # the Markdown (--json: {body, textRev})
gunk text <item> --replace "old exact text" --with "new"   # preferred edit
gunk text <item> --set file.md                             # whole-body replace, last resort
```

**Prefer `--replace`.** It changes one exact, unique occurrence and merges with people typing at the same time; if the
text isn't found exactly once it fails (409): re-read and include more context. `--set` replaces the whole body only if
nobody wrote since the revision it read (or `--if-rev`); on 409 it refuses, so use `--replace` rather than clobber.

## References

Use these Markdown references in a body:

- Inline link: `[Notes](gunk:ID)`
- Preview card: `![Notes](gunk:ID#preview)`
- Live read-only document: `![Notes](gunk:ID#embed)`
- Embedded app: `![Board](gunk:ID#app)` (target must have `index.html`)

Replace ID with the full 32-character item ID, never a slug, capability or share
token. References don't grant access.

```sh
gunk links <item> --json                       # items it references
gunk backlinks <item> --limit 5 --json         # items that reference it
gunk backlinks <item> --cursor <cursor> --json # next page in that direction
```

Each call returns one hop of readable summaries as `{items, cursor}`. Follow the
cursor even if items is empty; stop at null. Limit counts candidates (1–20,
default 10). Edits can take a few seconds to appear. Use `gunk get` for a chosen item.

## JSON data

```sh
gunk get <item> /todos              # value at a JSON pointer (--json: {path, dataRev, value})
gunk merge <item> /todos/t1 '{"done":true}'
gunk set <item> /todos/t1/title '"Buy milk"'   # values are JSON: quote strings
gunk append <item> /log '{"at":"…"}'           # PLAN's `push` for arrays, renamed (push uploads files)
gunk del <item> /todos/t1
```

Missing parent objects are created. Replacing an **object or the root** with `set` needs `--if-rev <dataRev>` (or
`--force`); `merge` doesn't. Every write bumps `dataRev`; a stale `--if-rev` fails with 409 and the current revision.

## Revisions, history, watching

`textRev` and `dataRev` only grow. The server snapshots body + data at most every 10 minutes before a write:
`gunk history <item>` lists them, `gunk restore <item> <historyId>` brings one back (and is itself undoable).
`gunk watch <item>` streams data ops, text deltas and presence as lines (`--json`: NDJSON of the protocol messages;
`--data`/`--text`/`--presence` to filter, `--count n` to stop after n, `--as <name>` to show up to peers). It
reconnects by itself after restarts, network errors, share changes and link expiry, and exits only when the item is
deleted or the server refuses a new link.

## Sharing

```sh
gunk share <item> --read     # anyone with the view link can read
gunk share <item> --write    # view link + edit link (edit can write body and data)
gunk share <item> --none     # private again: links stop working at once, live sockets close
gunk share <item> --rotate both   # new links, old ones dead
gunk open <item> [--print]   # short-lived owner link for the user, in their browser
```

Default is `none`. Only hand out the `edit:` link to people who should write. For a note without `index.html`, the
`view:` link shows the rendered Markdown and the `edit:` link opens it in a live editor anyone with the link can type in.

## People, teams and the org

Items are private to their owner (and admins) unless shared. Inside the org there are two more audiences, each
`none|read|write`: the item's **team** (`--team-access`) and **everyone in the org** (`--org-access`). Org-visible
items show up for every user of the server: don't open something to the org unless the user asked.

```sh
gunk new "Retro" --team design                  # filed in a team; its members can edit (--team-access read to limit)
gunk push ./app --team design --org-access read # whole org can view
gunk new "Scratch" --private                    # only you, even with a default team
gunk share <item> --team-access read --org-access none   # change it later; --owner <email> / --to-team hands it over
gunk ls --mine | --team design | --org          # slices of what you can see (default: all of it)
gunk teams; gunk teams members design           # your teams; who's in one
gunk config team design                         # default --team for new/push on this server
```

Admins and team owners also have `gunk teams create|add|rm`, `gunk invite create [<email>] [--team t]` (prints a
link to send; nothing is emailed) and `gunk tokens create <name> [--team t] [--scope ro|rw]` (`--team` makes a team
service token whose items belong to the team).

## Lifetime

Items never expire unless given a TTL: `--ttl 7d` (also `30m`, `2h`, `4w`; max 365d) on `new`/`push`, after which the
server deletes it. `--pin` marks it keep-forever and clears any TTL; `gunk pin <item> --unpin --ttl 30d` reverses
that. Use a TTL for scratch and throwaway shares; pin what the user wants to keep. `gunk rm <item>` deletes now.

## Moving items

`gunk export <item> out.tar` writes `meta.json`, `body.md`, `data.json`, `files/…`; `gunk import out.tar` creates
a new item from it. **An import is private** (link access `none`) unless you pass `--read`/`--write`, or
`--keep-sharing` to restore the export's link access (with new links: the old ones never carry over).
`--id <item>` imports into an existing item instead: it overwrites the body and data but **overlays files** (the
archive's are uploaded, the item's others stay); add `--sync` to also delete files the archive doesn't have.
