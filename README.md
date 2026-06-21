# PocketBase with Litestream

Deploy PocketBase on Railway with an optional Litestream replica for S3-compatible backups.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/pocketbase-s3-backups?referralCode=asepsp&utm_medium=integration&utm_source=template&utm_campaign=generic)

## Features
- Pinned PocketBase binary via `PB_VERSION` with optional `PB_SHA256` verification
- Small multi-stage Alpine image
- Non-root PocketBase runtime
- `$PORT`-aware entrypoint for Railway
- Docker and Railway health checks at `/api/health`
- Persistent data directory at `/data`
- Optional Litestream replication to S3-compatible storage

## Railway Variables

Required for PocketBase:

```env
PORT=8080
DATA_DIR=/data
```

Required only when `LITESTREAM_ENABLED=true` and you want replication. The default values below assume a Railway Bucket service named `Bucket`:

```env
LITESTREAM_BUCKET=${{ Bucket.BUCKET }}
LITESTREAM_ENDPOINT=${{ Bucket.ENDPOINT }}
LITESTREAM_REGION=${{ Bucket.REGION }}
LITESTREAM_ACCESS_KEY_ID=${{ Bucket.ACCESS_KEY_ID }}
LITESTREAM_SECRET_ACCESS_KEY=${{ Bucket.SECRET_ACCESS_KEY }}
LITESTREAM_FORCE_PATH_STYLE=false
```

Replace `Bucket` with the actual Railway Bucket service name if you renamed it.

For any other S3-compatible provider, replace those references with the provider's bucket name, endpoint, region, access key, and secret key:

```env
LITESTREAM_BUCKET=my-pocketbase-backups
LITESTREAM_ENDPOINT=https://s3.example.com
LITESTREAM_REGION=us-east-1
LITESTREAM_ACCESS_KEY_ID=...
LITESTREAM_SECRET_ACCESS_KEY=...
LITESTREAM_FORCE_PATH_STYLE=false
```

For MinIO, use the MinIO bucket name, endpoint, access key, and secret key, and usually set:

```env
LITESTREAM_FORCE_PATH_STYLE=true
```

Set `LITESTREAM_RESTORE_ON_START=true` only when restoring into a fresh volume.

## Persistence

Attach a Railway volume at `/data` so PocketBase keeps `data.db`, uploaded files, and other runtime data across deploys.
