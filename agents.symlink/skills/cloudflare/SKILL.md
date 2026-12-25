---
name: cloudflare
description: Cloudflare architecture, errors, cf CLI, Wrangler, Workers, deployments, storage, Agents, Sandbox, Access, Turnstile and web performance.
---

Read only the matching `~/.agents/guides/cloudflare/<name>/SKILL.md` before work.
Resolve references from that guide's directory. Follow other named Cloudflare
skills there too, not in `~/.agents/skills`.

- Product selection, architecture, proxy errors: `cloudflare`
- CLI, resources, migration: `cf-cli`; existing Wrangler projects: `wrangler`
- Worker code/config: `workers-best-practices`; initial local setup: `cloudflare-app-bootstrap`; dev/debug: `workers-development`; CPU/memory: `workers-profiling`
- Web frameworks: `frameworks-on-cloudflare`; Next.js/vinext: `nextjs-on-cloudflare`
- Agents SDK: `agents-sdk`; Durable Objects: `durable-objects`; Git storage: `artifacts`
- Analytics, Pipelines, Iceberg, R2 SQL: `basin`; durable logs/streams: `k2`
- Sandbox SDK: `sandbox-stable` or `sandbox-next` by version; upgrade: `sandbox-migrate-to-next`
- Access, Zero Trust, SASE: `cloudflare-one`; migration planning: `cloudflare-one-migrations`; Gateway Forward: `gateway-workers`
- Email routing/sending: `cloudflare-email-service`; feature flags: `flagship`
- Turnstile: `turnstile-spin`; page speed/Core Web Vitals: `web-perf`
