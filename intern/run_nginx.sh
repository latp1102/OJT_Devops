#!/bin/sh
# Muc 4.1.2 - chay trang tinh bang image nginx co san.
# Chay lai nhieu lan khong loi: xoa container cu cung ten truoc khi tao moi.
set -e

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

docker rm -f web-tinh 2>/dev/null || true

docker run -d \
  --name web-tinh \
  --restart unless-stopped \
  -p 8081:80 \
  -v "$SCRIPT_DIR/site:/usr/share/nginx/html:ro" \
  nginx:1.27-alpine
