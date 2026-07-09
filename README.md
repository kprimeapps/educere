# Educore

Single-file school management app (`index.html`, vanilla JS + [Supabase](https://supabase.com)). One deployment serves every institution — the **slug** entered on the login screen is the only differentiator.

## Login model

| Slug entered | Result |
| --- | --- |
| a real institution account name (e.g. `greenfield-academy`) | that school's workspace, after email/password (staff) or phone+PIN (teacher/parent) |
| `platform` (reserved) | **Platform Console** — create/manage institutions, after a `platform_admins` login |

### Platform console
Reach it either way:

```
https://<your-domain>/platform        # URL path
```
…or just type `platform` as the account name on the login screen. Both land on the
platform-admin sign-in (a `platform_admins` account), then the institutions console.

### Portal deep links
Teachers and parents can be sent straight to their sign-in:

```
https://<your-domain>/?school=greenfield-academy&portal=teacher
https://<your-domain>/?school=greenfield-academy&portal=parent
```

The last-used workspace is remembered on the device, so returning users skip the slug step.

## Backend

Supabase project `nqdvuiusryperaewdkga` — Postgres (RLS), Auth, and Edge Functions
(`provision-institution`, `create-portal-user`). The anon key embedded in `index.html`
is public by design; row-level security enforces data boundaries. Function secrets live
in Supabase env vars, not in this repo.

## Hosting — Cloudflare Pages

This is a static site with **no build step**.

1. Cloudflare dashboard → **Workers & Pages** → **Create** → **Pages** → **Connect to Git**.
2. Select `kprimeapps/educere`, branch `main`.
3. Build settings: **Framework preset = None**, **Build command = (empty)**, **Build output directory = `/`**.
4. Deploy. `index.html` is served at the root; `_headers` controls caching.

Every push to `main` triggers an automatic redeploy.

## Local preview

```
python3 -m http.server 4599   # then open http://localhost:4599/index.html
```
