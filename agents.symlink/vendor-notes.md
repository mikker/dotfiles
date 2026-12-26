# Skill sources

- [Sentry CLI 4.9.0](https://cli.sentry.dev/.well-known/skills/sentry-cli/SKILL.md) — the URL tracks the latest release. `SKILL.md` SHA-256: `f4dba3804a8ad7db3d1d639be2435581c534d16ce42e94b80650cc93da0f05a5`. Feedback consent is covered by the global instructions.
- [Unslop by Cursor, from pstack](https://github.com/cursor/plugins/blob/3f7f415a493a0d5d42c8a178469f0146e8e7f6a1/pstack/skills/unslop/SKILL.md)
- [Community Rails Hotwire, from pproenca/dot-skills](https://github.com/pproenca/dot-skills/tree/cf93c57cac89d6fc3e4194686000411567f5caf3/skills/.experimental/rails-hotwire)

## Local Hotwire notes

See `git show 616e394 -- agents.symlink/skills/rails-hotwire` for the original examples.

- Start with prefetch, declarative lifecycle broadcasts and morphing refreshes. Keep GETs safe and distinguish speculative requests (`X-Sec-Purpose`) in analytics. Measure whole visits: a remote frame per row multiplies requests, and each refresh can cause a GET per subscriber. Enable morphing on the page. Use granular streams where precision or measured cost warrants it.
- Trigger operation-specific broadcasts explicitly. For imports, suppress per-record broadcasts and notify once after success. Shared partials can't assume a recipient's `Current.user`. Scope sensitive content on the server; browser personalization is for presentation only.
- Give each representation a distinct DOM ID and test that stream targets exist. Scope Stimulus targets per controller, initialize on connect and update on input.
- Strip transient UI with `data-turbo-temporary`, reset widgets before caching and release resources on disconnect. Put `turbo-cache-control` in the head: `no-preview` retains history snapshots; `no-cache` does not.
- Distinguish network failures (`turbo:fetch-request-error`), HTTP errors and `turbo:frame-missing`. Report the missing frame ID, URL and status before recovery. For login breakout, `turbo-visit-control` set to `reload` can cause a second GET; test flash preservation. `_top` doesn't fix missing frames in `src` responses. Turbo has no built-in redirect stream action.
