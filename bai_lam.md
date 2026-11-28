# Bài làm DevOps - ShopLite

Họ tên: ................................
Mã sinh viên: ................................
Lớp: ................................
Repository: https://github.com/<tk>/<repo>

## Pha 1 (không dùng AI) - tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [x] 4.2.1 Dockerfile  - [x] 4.2.2 docker-compose  - [x] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `docker compose up` báo thiếu biến / db nhận mật khẩu rỗng | `db` dùng `${DB_PASS}` nhưng `.env.example` khai báo `DB_PASSWORD` | Đổi khoá thành `${DB_PASSWORD}` cho cả db và app | `cp junior/.env.example junior/.env && docker compose -f junior/docker-compose.yml up -d --build` |
| 2 | App không kết nối được CSDL (health db DOWN) | `DB_HOST: localhost` trỏ vào chính container app | Đổi `DB_HOST: db` (tên dịch vụ trong network) | `curl http://localhost:8080/actuator/health` thấy `db: UP` |
| 3 | Qua proxy trả 502 Bad Gateway | `proxy_pass http://app:8081` nhưng app nghe cổng 8080 | Sửa `proxy_pass http://app:8080` trong `junior/nginx/default.conf` | `curl -i http://localhost:8080/api/products` trả 200 |
| 4 | Nginx không phân giải được `app` | Các dịch vụ không chung network tự khai báo | Khai báo `networks: noi-bo` ở cấp gốc và gắn cho cả 3 dịch vụ | `docker network inspect shoplite-prod_noi-bo` thấy đủ 3 container |
| 5 | App chết rồi phải khởi động lại lúc db chưa sẵn sàng | `depends_on` dạng danh sách chỉ chờ container start, không chờ db healthy | Thêm `healthcheck` cho db, dùng `depends_on: db: condition: service_healthy` | `docker inspect shoplite-prod-app-1 --format '{{.RestartCount}}'` = 0 |
| 6 | Không có trạng thái healthy | Thiếu `healthcheck` | Thêm `healthcheck` db (`pg_isready`) và app (`wget /actuator/health`) | `docker ps` thấy cả db và app `(healthy)` |
| 7 | Container không tự bật lại khi lỗi | Thiếu chính sách restart | Thêm `restart: unless-stopped` cho mọi dịch vụ | `docker inspect ... RestartPolicy.Name` |

### Pipeline phát hành (release.yml): lỗi đã sửa

| # | Lỗi | Cách sửa |
|---|---|---|
| 1 | `java-version: '11'` trong khi dự án dùng JDK 17 | Đổi sang `'17'` |
| 2 | Chạy `./gradlew test` ở thư mục gốc (không có gradlew) | Thêm `working-directory: app` và `chmod +x gradlew` |
| 3 | Login GHCR bằng `secrets.GHCR_TOKEN` (không tồn tại) | Dùng `secrets.GITHUB_TOKEN`, thêm `permissions: packages: write` |
| 4 | Build context `.` nhưng Dockerfile nằm ở `app/` | Đổi `context: ./app` |
| 5 | Tên owner có thể chứa chữ hoa (GHCR yêu cầu chữ thường) | Thêm bước `OWNER_LC=${GITHUB_REPOSITORY_OWNER,,}` |
| 6 | Đẩy image dù test có thể fail | Đặt bước test trước bước build/push |
| 7 | Chỉ có một tag | Thêm tag `latest` |
| 8 | `/api/version` không trả đúng tên tag | Truyền `APP_VERSION=${{ github.ref_name }}` qua `build-args` |

### Phần nâng cao đã làm

- Chỉ proxy mở cổng ra máy; db và app không publish cổng, mọi dịch vụ `restart: unless-stopped`.
- Giới hạn bộ nhớ app: `mem_limit: 512m`.
- Release chỉ đẩy image khi test xanh, có thêm tag `latest`.
- Image phát hành trả `/api/version` đúng tên tag nhờ `APP_VERSION`.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Vì sao proxy Nginx trả 502? | Kiểm tra `proxy_pass` và cổng app | Giữ: đổi `app:8081` -> `app:8080`, đúng cổng app |
| 2 | App không thấy db dù db đã chạy | Đổi `DB_HOST` sang tên service | Giữ: `DB_HOST: db`, đúng DNS nội bộ Docker |
| 3 | Làm sao app chờ db sẵn sàng? | Dùng `healthcheck` + `depends_on.condition` | Giữ: kết hợp `pg_isready` và `service_healthy` |
| 4 | Image vượt 350MB? | Gợi ý dùng base JRE alpine và bỏ layer `chown` | Giữ: `eclipse-temurin:17-jre-alpine` + `COPY --chown`, còn ~112MB |
| 5 | Tên image GHCR bị lỗi chữ hoa | Hạ chữ thường owner bằng `${GITHUB_REPOSITORY_OWNER,,}` | Giữ: thêm bước tạo `OWNER_LC` |
