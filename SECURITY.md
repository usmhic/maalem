# Security policy

## Supported versions

Security fixes are made on `main` and released as a new patch version. Only the latest
release is supported.

| Version | Supported |
| --- | --- |
| Latest `0.x` release | Yes |
| Older releases | No |

## Reporting a vulnerability

Please do not open a public issue for a security problem.

Report it privately through GitHub: open the repository's **Security** tab and choose
**Report a vulnerability** ([direct link](https://github.com/usmhic/maalem/security/advisories/new)).
Include what is affected (API, web app, mobile app, Docker setup), how to reproduce it, and
the impact you expect.

You will get an answer within a week. Once a fix is released, the advisory is published
with credit to you, unless you prefer to stay anonymous.

Areas where reports are especially welcome: authentication and tokens, payment callbacks
and amounts, access to other users' bookings, messages or files, and file uploads.

## Keeping a deployment safe

- Never commit secrets. `.env` files are ignored by Git; use `.env.example` as a template.
- Set real values for `DJANGO_SECRET_KEY`, `JWT_SECRET` and `POSTGRES_PASSWORD` on any
  server, and keep the admin at a hard-to-guess `DJANGO_ADMIN_URL`.
- Run `MAALEM_ENV=production` for real customers: it refuses the sandbox payment gateway
  and turns on the HTTPS security settings.
- Apply new releases promptly. See [docs/deployment.md](docs/deployment.md).
