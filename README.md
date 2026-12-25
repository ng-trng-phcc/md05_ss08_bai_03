# Rikkei DevOps — Module 05 / Session 08 / Exercise 03

## Mục tiêu

Build ứng dụng Spring Boot thành Docker image nhiều stage, gắn version, đăng nhập GitHub Container Registry (GHCR) bằng PAT an toàn, publish image, rồi xác minh package và digest.

## Nguồn ứng dụng — công khai minh bạch

Không tìm thấy QuickBite `payment-service` trong kết quả discovery của SS07 Exercise 03. Theo phê duyệt của người dùng, bài này dùng nguyên ứng dụng **QuickBite user-service** từ [md05_ss05_bai_04](https://github.com/ng-trng-phcc/md05_ss05_bai_04), source commit `5734a76ee28cc9a4fd164294fc3ac2b0080b2b9`. `payment-service` chỉ là alias tên package GHCR bắt buộc cho bài tập; Java package, `spring.application.name`, nghiệp vụ và JAR vẫn là `user-service`. **Image không triển khai và không được mô tả là có chức năng thanh toán.**

Giữ Java 17, Spring Boot 4.1.0, Gradle Wrapper 9.5.1 và `user-service.jar`. Dockerfile build ở stage JDK, runtime dùng JRE Java 17, chỉ copy executable JAR và chạy non-root. Các giá trị DB/JWT/mật khẩu demo cần cung cấp qua environment khi chạy ứng dụng; không có giá trị thật nào được bake vào image.

## GHCR image naming

```text
ghcr.io/NAMESPACE/IMAGE_NAME:VERSION
ghcr.io/ng-trng-phcc/payment-service:1.0.0
```

Tag `1.0.0` là tên phiên bản có thể thay đổi. Digest `sha256:…` của manifest mới là định danh nội dung bất biến.

## PAT thay vì mật khẩu GitHub

GitHub Container Registry Docker CLI yêu cầu **Personal Access Token (classic)**. Tạo token `rikkei-ss08-bai03-ghcr` với thời hạn ngắn, chỉ scope `write:packages`; bỏ `repo` nếu giao diện tự chọn. Không cấp `delete:packages`, workflow hoặc admin. Tạo tại [GitHub classic PAT form](https://github.com/settings/tokens/new?scopes=write:packages).

Nhập PAT trực tiếp ở prompt ẩn, không gửi qua chat, không ghi vào shell history/file. `--password-stdin` chuyển secret qua stdin thay vì tham số tiến trình. Dùng Docker config riêng (`DOCKER_CONFIG`) cho bài này, không dùng hoặc logout config chung.

## CLI

Build từ root repository:

```bash
docker build -t rikkei-ss08-bai03-service:1.0.0 .
```

Đăng nhập và kiểm tra package collision từ terminal tương tác (dùng đúng Docker socket riêng của bài):

```bash
export DOCKER_HOST="unix:///tmp/opencode/md05_ss08_bai_03/rootless-engine/runtime/docker.sock"
./scripts/authenticate-and-check-package.sh
```

Script sẽ prompt ẩn, chạy Docker login với `--password-stdin`, rồi kiểm tra metadata package bằng PAT trong biến môi trường tạm thời. Không dán token vào command.

Tag và publish sau khi xác minh package/version chưa có nội dung không liên quan:

```bash
docker tag rikkei-ss08-bai03-service:1.0.0 ghcr.io/ng-trng-phcc/payment-service:1.0.0
docker push ghcr.io/ng-trng-phcc/payment-service:1.0.0
```

Pull sau khi package được đặt Public:

```bash
docker pull ghcr.io/ng-trng-phcc/payment-service:1.0.0
# Pin nội dung sau khi lấy digest thực tế từ push/manifest:
docker pull ghcr.io/ng-trng-phcc/payment-service@sha256:<DIGEST_THỰC_TẾ>
```

Các lệnh thực thi và trạng thái thật được ghi tại [`homework/session_08/exercise_03/linux_commands.txt`](homework/session_08/exercise_03/linux_commands.txt). Báo cáo package: [`docs/package-verification.md`](docs/package-verification.md). Nghiên cứu: [`docs/research-notes.md`](docs/research-notes.md). Bảo mật: [`docs/authentication-and-security.md`](docs/authentication-and-security.md).

## Package và kết quả xác minh

- Image ref yêu cầu: `ghcr.io/ng-trng-phcc/payment-service:1.0.0`
- Package URL: [GitHub Packages / payment-service](https://github.com/users/ng-trng-phcc/packages/container/package/payment-service). Package ID `18385398`, version ID `1843804590`, tag `1.0.0`, digest `sha256:be9ea5586b301d65b0860a98d5f7a92eeabc465dca2f7496f5872ec8944ce41f`.
- Package hiện Public, được link với `ng-trng-phcc/md05_ss08_bai_03`, và đã xác minh anonymous pull theo tag và digest.

## Troubleshooting `denied: requested access to the resource is denied`

Kiểm tra lần lượt username, hostname `ghcr.io`, namespace, PAT classic còn hạn, scope `write:packages`, quyền package hiện hữu, yêu cầu SSO của tổ chức, `DOCKER_CONFIG`/Docker context và kết nối registry. Không thêm quyền rộng hoặc `delete:packages` để chữa lỗi. Tài liệu: [GitHub Container Registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry), [Docker login](https://docs.docker.com/reference/cli/docker/login/).

## Evidence

Ảnh chụp thật và checksum nằm trong `homework/session_08/exercise_03/`. Có hai ảnh GitHub Packages/version thật; các terminal evidence screenshots chưa hoàn tất nên không được giả lập.
