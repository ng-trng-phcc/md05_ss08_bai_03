# Package verification — SS08 Exercise 03

## Provenance

- Actual source: QuickBite **user-service**.
- Original repository: <https://github.com/ng-trng-phcc/md05_ss05_bai_04>.
- Original source commit: `5734a76ee28cc9a4fd164294fc3ac2b0080b2b9`.
- Source substitution: explicitly approved. `payment-service` is only the required educational GHCR package alias; no payment functionality is claimed.
- Java 17 / Spring Boot 4.1.0 / Gradle Wrapper 9.5.1 / JAR `user-service.jar`.

## Docker build

- Host: openSUSE Tumbleweed workstation, assignment-specific rootless Docker Engine 29.9.2.
- Daemon data root: `/tmp/opencode/md05_ss08_bai_03/rootless-engine/data`, isolated from the previously running shared SQL Server workload.
- Platform: `linux/amd64`; storage driver `overlayfs`.
- Local tag: `rikkei-ss08-bai03-service:1.0.0`.
- Final local image ID after verifying the registry tag and aligning the assignment-specific local tag: `sha256:be9ea5586b301d65b0860a98d5f7a92eeabc465dca2f7496f5872ec8944ce41f`.
- Docker inspect size: 391,765,578 bytes (392 MB rounded in image listing; content size reported about 132 MB).
- Runtime user: `10001:10001`; entrypoint `java -jar app.jar`.
- OCI labels include source repo, version 1.0.0, truthful user-service/assignment-alias description, and original source commit.
- Builder’s Gradle `bootJar` succeeded; runtime copies only `user-service.jar` to `/app/app.jar` and has no project source or Gradle tooling.
- JAR extracted from the pulled published image and locally rebuilt source JAR both have SHA-256 `38667ace912f5a4baf70b0027f242ef3712a557db1f6a1ac6d80d01ac601d5f6`.
- Local image ID differs from the GHCR index digest, as expected: it identifies local image config while registry digest identifies a manifest/index. Local and remote RootFS layer DiffIDs were independently inspected and matched.

## Test limitation

`./gradlew --no-daemon --max-workers=2 clean test bootJar` was run with the provisioned Java 17 toolchain. The preserved original `UserServiceApplicationTests.contextLoads()` test failed during Spring context startup because PostgreSQL is not running/available. This is recorded as an environment/integration limitation; no database was started for this image-publishing exercise. The Docker build’s internal `bootJar` task succeeded, and the executable JAR was verified independently.

## GHCR package

| Field | Verified value |
|---|---|
| Registry | `ghcr.io` |
| Owner / namespace | `ng-trng-phcc` |
| Package | `payment-service` (user-service assignment alias) |
| Image reference | `ghcr.io/ng-trng-phcc/payment-service:1.0.0` |
| Package URL | <https://github.com/ng-trng-phcc/md05_ss08_bai_03/pkgs/container/payment-service> |
| User package URL | <https://github.com/users/ng-trng-phcc/packages/container/package/payment-service> |
| Package ID | `18385398` |
| Version ID | `1843804590` |
| Version tag | `1.0.0` |
| Published index digest | `sha256:be9ea5586b301d65b0860a98d5f7a92eeabc465dca2f7496f5872ec8944ce41f` |
| Push manifest size | 856 bytes (not total image size) |
| Package API creation | `2026-12-25T14:58:48Z`; version `2026-12-25T14:58:49Z` |
| Visibility | **Public** (verified on public GitHub package page) |
| Linked repository | **`ng-trng-phcc/md05_ss08_bai_03`** (verified in package settings/public package page) |

## Actual remote checks

- PAT-authenticated collision check before push returned no pre-existing `payment-service` package.
- Docker login with user-entered classic PAT through `--password-stdin`: actual `Login Succeeded`.
- Local source and GHCR target tag IDs matched before push.
- Push succeeded with `1.0.0: digest: sha256:be9ea5586b301d65b0860a98d5f7a92eeabc465dca2f7496f5872ec8944ce41f size: 856`.
- Buildx remote inspection found OCI index digest above, `linux/amd64` manifest digest `sha256:75e3c007db82899df1ed47eecdfd8b697daab2be091a302ac035e3a19fddfdf4`, and attestation digest `sha256:5d7a71bfeace0ff6d07902844ab7e7b6828fff0ff8394388b4d83eac467b8580`.
- Authenticated pull by tag and exact index digest succeeded before logout.
- After the package was made Public, a fresh empty Docker config received an anonymous registry token and `docker pull` by tag and exact digest both succeeded. The digest printed by both pulls was `sha256:be9ea5586b301d65b0860a98d5f7a92eeabc465dca2f7496f5872ec8944ce41f`.
- Public package page rendered without authentication and showed `payment-service 1.0.0 Public` plus the linked repository.
