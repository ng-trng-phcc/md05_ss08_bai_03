# Research notes — SS08 Exercise 03

Research date: 2026-12-25.

## Source decision

SS07 Exercise 03 discovery found no authentic QuickBite `payment-service` in the searched local workspace/history or SS05 remote tree. The selected approved source is QuickBite **user-service** at <https://github.com/ng-trng-phcc/md05_ss05_bai_04>, commit `5734a76ee28cc9a4fd164294fc3ac2b0080b2b9a`. The user approved publishing that unchanged application identity under the educational GHCR package alias `payment-service`; no payment functionality is claimed. Java 17, Spring Boot 4.1.0, Gradle Wrapper 9.5.1 and `user-service.jar` are preserved.

## GitHub Container Registry

Official reference: <https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry>

- GHCR Docker CLI supports a Personal Access Token (classic); fine-grained PATs do not support Packages access for this registry operation.
- `write:packages` is required for upload and write metadata. `read:packages` permits read/download; `delete:packages` is for deletion and is not needed. A PAT classic selected with `write:packages` also has package read/write per the UI/docs. No `repo`, delete, workflow or administration scope was used for Docker authentication.
- GitHub warns its token UI may automatically select broad `repo` with `write:packages`; the specific link <https://github.com/settings/tokens/new?scopes=write:packages> avoids that preselection. The user created the PAT manually.
- Login uses the hostname only: `docker login ghcr.io --username ng-trng-phcc --password-stdin`. Docker docs say stdin avoids exposing the secret in shell history or process command arguments. Docker may use a credential helper or store base64-encoded auth in `config.json`; this run used a mode-0700 assignment-only config path and mode-0600 file.
- Image reference format is `ghcr.io/NAMESPACE/IMAGE_NAME:VERSION`; exact assignment reference is `ghcr.io/ng-trng-phcc/payment-service:1.0.0`.
- A tag is a mutable name; a manifest digest `sha256:…` identifies immutable content. `docker push` output manifest size is distinct from uncompressed/local image size.
- A new user-scoped package is Private by default. Public Container registry packages allow anonymous pulls. Making it Public in GitHub UI is consequential and GitHub warns it cannot be made private again.
- CLI push does not automatically link a package to a repository. `org.opencontainers.image.source=https://github.com/ng-trng-phcc/md05_ss08_bai_03` is present, but a post-publish UI connection still must be checked because GitHub API metadata reported no repository association initially.

## Docker CLI references

- Login / `--password-stdin`: <https://docs.docker.com/reference/cli/docker/login/>
- Tag syntax: <https://docs.docker.com/reference/cli/docker/image/tag/>
- Push: <https://docs.docker.com/reference/cli/docker/image/push/>
- Pull by tag or digest: <https://docs.docker.com/reference/cli/docker/image/pull/>

`docker tag SOURCE TARGET` adds a name to the same image; it does not rebuild. Hostname, namespace, image name and tag determine the target. `docker pull name@sha256:digest` requests a specific immutable manifest.

## Base images

Docker Buildx resolved these official Temurin Alpine 17 image indexes for `linux/amd64`; Dockerfile pins the index digest:

- Builder `eclipse-temurin:17-jdk-alpine`: index `sha256:c4ca466f9ff25bdb4d28ff87199655c027d37b00226469e61d53f5fa11aae873`; amd64 manifest `sha256:bdf000e05820e32750a6d690aea31f893572b4e6ad2564b8501ae022c9f6336e`.
- Runtime `eclipse-temurin:17-jre-alpine`: index `sha256:2b4113ae80e31f103b284dd3bc3e008add670cf8555417b5b289fa1128f2f0a3`; amd64 manifest `sha256:0e5c2d2e99462c0f26e29af1c22e20ff766934fceac545ffe65d1a73dd0d723c`.

The multi-stage build runs Gradle `bootJar`; runtime copies only the executable `user-service.jar`, runs non-root and has no project source or Gradle tooling. Source and image builds passed.

## Denied-access guidance (not observed in this run)

The assignment quotes `denied: requested access to the resource is denied` as a scenario; it is not evidence this run produced that error. If observed, check correct username, `ghcr.io`, owner namespace, classic PAT/expiry/scope, existing package access rules, organization SSO requirements, isolated Docker config/context/daemon and registry connectivity. Do not grant broad scopes or `delete:packages` merely to bypass an error.

## Collision check and publish result

Initial GitHub CLI auth had no `read:packages`; its 403 and the unauthenticated GHCR 401 were not treated as proof of absence. After the user entered a new PAT with `write:packages` at the hidden prompt in a protected terminal, the authenticated API successfully returned no `payment-service` package before push. After successful push, package ID `18385398` and version ID `1843804590` were retrieved; version metadata lists tag `1.0.0` and digest `sha256:be9ea5586b301d65b0860a98d5f7a92eeabc465dca2f7496f5872ec8944ce41f`. Package began Private (GitHub default), then was changed to Public in the package settings UI. The public page shows the linked repository `ng-trng-phcc/md05_ss08_bai_03`. Anonymous manifest/pull verification passed after that change.
