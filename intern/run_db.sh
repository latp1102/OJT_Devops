#!/bin/sh
# Muc 4.1.3 - chay PostgreSQL bang image co san.
# Chay lai nhieu lan khong loi: xoa container cu cung ten truoc khi tao moi.
# Du lieu nam trong volume co ten pgdata-thu nen van con khi tao lai container.
set -e

docker rm -f db-thu 2>/dev/null || true

docker run -d \
  --name db-thu \
  --restart unless-stopped \
  -p 5433:5432 \
  -e POSTGRES_DB=shoplite \
  -e POSTGRES_USER=shoplite \
  -e POSTGRES_PASSWORD=thu123 \
  -v pgdata-thu:/var/lib/postgresql/data \
  postgres:16-alpine
