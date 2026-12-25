# Authentication and security

## Source audit

Actual application is QuickBite **user-service**, not payment-service. `payment-service` is the assignment GHCR alias only; Java packages, application identity, business logic and JAR remain user-service. No payment capability is claimed.

In the assignment copy only, previously hard-coded DB credentials and JWT fallback became required environment substitutions. DataSeeder demo password is supplied through required `DEMO_USER_PASSWORD`, not a Java literal. DB host/port/name/username/password and JWT secret are external environment values. No credentials were added to source resources, Dockerfile, build args, OCI labels or JAR. Original source repo is untouched.

The built/pulled runtime JAR was extracted and checked: `application.yml` contains environment placeholders and no former database/JWT/demo fallback literals. The runtime container contains only `/app/app.jar`, uses Java 17 and UID/GID 10001, and has no Gradle/project source. `.dockerignore` excludes Git, build/cache, environment/config/key files and unrelated data. Generated JAR is ignored by Git.

## PAT and Docker auth

- Type: Personal Access Token (classic), entered manually by user.
- Scope requested/used: `write:packages` only; no `repo`, `delete:packages`, workflow or admin scope requested.
- Hidden `read -s` prompt in a dedicated Kitty window, then Docker `--password-stdin`. Actual login result: `Login Succeeded`.
- Isolated Docker config used only for this assignment, at a protected temporary path with directory mode 0700/file mode 0600. Shared Docker config and GitHub CLI authentication were not changed.
- After authenticated push/metadata/pull operations, `docker logout ghcr.io` ran with the assignment config active; that config directory was removed and its absence verified. Token variables were unset. User may revoke the specific token at <https://github.com/settings/tokens>.

## Observed errors and limitations

- Default Docker socket `/var/run/docker.sock` had no active system daemon. Assignment used a separate rootless Engine/data root.
- A probe of the shared rootless daemon exposed an existing SQL Server container. It was not used for assignment builds. The assignment rootless daemon has independent data root `/tmp/opencode/md05_ss08_bai_03/rootless-engine/data`, and its initial containers/images counts were zero. The shared rootless daemon was restored and SQL workload verified running.
- Rootless helper initially could not find `sysctl` because PATH lacked `/usr/sbin`; after PATH correction and isolated runtime/data root, daemon started.
- The preserved Spring context test failed because PostgreSQL was unavailable; no database was started. This does not invalidate `bootJar`/container build verification, but application integration was not proven.
- No GHCR push denial occurred.

## Troubleshooting `denied: requested access to the resource is denied`

Potential causes: wrong username, registry hostname or namespace; expired/wrong PAT; missing `write:packages`; package-level permission restrictions; org SSO requirement; wrong Docker config/context/daemon; or registry/service availability. Check actual diagnostics and correct only the minimal cause; do not add broad `repo`/delete scopes to bypass.

## Cleanup

Assignment Docker auth directory was removed after `docker logout ghcr.io`; user shell variables were cleared. Shared Docker config and GitHub CLI auth were left untouched. The published package and version remain on GHCR. Revoke the named short-lived PAT manually when no longer needed; the public package remains pullable after token revocation.
