# PocketBase with S3 Backups

Deploy PocketBase on Railway with persistent storage and Litestream backups using S3-compatible storage.

This repository provides PocketBase deployment templates with automated database replication using Litestream. You can choose between Railway Bucket or MinIO as the backup target, depending on how you want to manage object storage.

## Deploy on Railway

Deploy PocketBase with Railway Bucket backups:

[![Deploy PocketBase with Railway Bucket](https://railway.com/button.svg)](https://railway.com/deploy/pocketbase-s3-backups?referralCode=asepsp&utm_medium=integration&utm_source=template&utm_campaign=generic)

Deploy PocketBase with MinIO backups:

[![Deploy PocketBase with MinIO](https://railway.com/button.svg)](https://railway.com/deploy/pocketbase-minio-backups?referralCode=asepsp&utm_medium=integration&utm_source=template&utm_campaign=generic)

## Available Templates

### PocketBase with Railway Bucket Backups

This version uses Railway Bucket as the S3-compatible storage target for Litestream backups.

Use this if you want the simplest Railway-native setup.

Best for:

* Simple one-click deployment
* Railway-native object storage
* Minimal manual configuration
* Users who want backups without managing an additional storage service

Railway lets users choose where the bucket objects are stored before deploying the template.

```txt id="a3lrej"
The bucket region is selected by the user before deployment.
The bucket region cannot be configured directly by the template.
```

### PocketBase with MinIO Backups

This version deploys PocketBase with MinIO as the S3-compatible storage target.

Use this if you want a self-hosted S3-compatible storage service inside the same Railway project.

Best for:

* Self-hosted object storage
* More control over S3-compatible storage
* Projects that prefer MinIO over managed bucket storage
* Users who want a portable backup target pattern

## Features

* PocketBase backend in a lightweight container
* Pinned PocketBase binary via `PB_VERSION`
* Optional `PB_SHA256` verification for reproducible builds
* Small multi-stage Alpine image
* Non-root PocketBase runtime
* `$PORT`-aware entrypoint for Railway
* Health check at `/api/health`
* Persistent data directory at `/data`
* Litestream replication for database backups
* S3-compatible backup target
* Safe restore behavior for fresh volumes only

## What Is PocketBase?

PocketBase is a lightweight open-source backend packed into a single Go binary.

It includes:

* Realtime database
* Built-in authentication
* File storage
* Admin dashboard
* REST API
* Realtime API
* Access rules
* JavaScript hooks
* Schema migrations

It is suitable for MVPs, prototypes, internal tools, dashboards, mobile apps, and small-to-medium applications.

## What This Repository Provides

This repository is focused on deploying PocketBase with persistent storage and database backups.

PocketBase handles the backend.
A persistent volume keeps the live application data.
Litestream replicates the PocketBase database to S3-compatible storage.

Depending on the selected template, the backup target can be:

* Railway Bucket
* MinIO

## Common Use Cases

* Rapid MVP backend
* Internal admin tools
* Mobile app backend
* SPA backend
* Small SaaS projects
* Lightweight realtime applications
* PocketBase deployment with database backups
* Projects that need simple deployment and safer recovery options

## Railway Variables

### Required for PocketBase

```env id="igfk5a"
PORT=8080
DATA_DIR=/data
```

Railway usually provides `PORT` automatically.
`DATA_DIR` defaults to `/data`.

### Optional PocketBase Build Variables

```env id="xihyux"
PB_VERSION=0.39.4
PB_SHA256=
```

Use `PB_VERSION` to pin the PocketBase release.

Use `PB_SHA256` if you want checksum verification during the image build. If left empty, checksum verification is skipped.

## Litestream Variables

Litestream is used for database replication.

```env id="g2j30b"
LITESTREAM_ENABLED=true
LITESTREAM_DB_PATH=/data/data.db
LITESTREAM_CONFIG_TEMPLATE=/etc/litestream.yml.template
LITESTREAM_CONFIG_PATH=/etc/litestream.yml
LITESTREAM_REPLICA_PATH=pocketbase/data.db
LITESTREAM_RESTORE_ON_START=false
```

## Railway Bucket Variables

For the Railway Bucket version, the S3-compatible variables are usually injected from the Railway Bucket service.

Example:

```env id="wdlu77"
LITESTREAM_BUCKET=${{ Bucket.BUCKET }}
LITESTREAM_ENDPOINT=${{ Bucket.ENDPOINT }}
LITESTREAM_REGION=${{ Bucket.REGION }}
LITESTREAM_ACCESS_KEY_ID=${{ Bucket.ACCESS_KEY_ID }}
LITESTREAM_SECRET_ACCESS_KEY=${{ Bucket.SECRET_ACCESS_KEY }}
LITESTREAM_FORCE_PATH_STYLE=true
```

If the Railway Bucket service has a different name, update the variable references to match the actual service name.

For example, if the service is named `Storage`, use:

```env id="8yrqoz"
LITESTREAM_BUCKET=${{ Storage.BUCKET }}
LITESTREAM_ENDPOINT=${{ Storage.ENDPOINT }}
LITESTREAM_REGION=${{ Storage.REGION }}
LITESTREAM_ACCESS_KEY_ID=${{ Storage.ACCESS_KEY_ID }}
LITESTREAM_SECRET_ACCESS_KEY=${{ Storage.SECRET_ACCESS_KEY }}
```

## MinIO Variables

For the MinIO version, Litestream should point to the MinIO service endpoint.

Example:

```env id="q9n3yb"
LITESTREAM_BUCKET=pocketbase-backups
LITESTREAM_ENDPOINT=http://minio:9000
LITESTREAM_REGION=us-east-1
LITESTREAM_ACCESS_KEY_ID=${{ MinIO.MINIO_ROOT_USER }}
LITESTREAM_SECRET_ACCESS_KEY=${{ MinIO.MINIO_ROOT_PASSWORD }}
LITESTREAM_FORCE_PATH_STYLE=true
```

The bucket must exist before Litestream can replicate to it.

Depending on your template setup, the bucket can be created by:

* MinIO initialization script
* Manual setup from the MinIO console
* A separate bucket creation command during startup

## Restore Behavior

Restore is disabled by default:

```env id="cywr2q"
LITESTREAM_RESTORE_ON_START=false
```

Only set this to `true` when restoring into a fresh volume.

```env id="uem32p"
LITESTREAM_RESTORE_ON_START=true
```

The entrypoint is designed to skip restore if the database already exists locally.

This avoids accidentally overwriting an existing PocketBase database during normal redeployments.

## Persistence

Attach a Railway volume at:

```txt id="6vynkh"
/data
```

PocketBase stores runtime data in this directory, including:

* `data.db`
* Uploaded files
* Collection data
* Application settings
* Auth data

Do not rely on the container filesystem for production data. Container filesystems are ephemeral and may be lost during rebuilds or redeployments.

## First-Time Setup

After the first successful deployment, open your Railway-generated domain and visit:

```txt id="devdlh"
https://your-app.up.railway.app/_/
```

Create your first PocketBase superuser account from the setup page.

If the setup page does not appear and you see a login screen instead, check the deployment logs. PocketBase may print a one-time setup link during first initialization.

You can also create a superuser through the PocketBase CLI if needed.

## PocketBase URLs

Admin dashboard:

```txt id="lnskkt"
https://your-app.up.railway.app/_/
```

REST API:

```txt id="ul519m"
https://your-app.up.railway.app/api/
```

Health check:

```txt id="s6q9fp"
https://your-app.up.railway.app/api/health
```

## Backup Notes

Litestream replication is useful for keeping a continuously replicated copy of the PocketBase database outside the main application volume.

However, it should not be treated as the only backup strategy for serious production systems.

For production use, you should also consider:

* Periodic restore testing
* Separate retention policy
* Bucket lifecycle rules
* Access key rotation
* Monitoring Litestream logs
* Manual snapshots before major upgrades
* Exporting critical data before risky migrations

Backups that are never restored are just expensive decoration. Test recovery before trusting it.

## Development

Build locally:

```bash id="h29ji7"
docker build -t pocketbase-s3-backups .
```

Run locally:

```bash id="vkfarc"
docker run --rm -p 8080:8080 \
  -e PORT=8080 \
  -e DATA_DIR=/data \
  -v pocketbase_data:/data \
  pocketbase-s3-backups
```

Open:

```txt id="u4ytx5"
http://localhost:8080/_/
```

## Environment Summary

```env id="xskdy4"
PB_VERSION=0.39.4
PB_SHA256=

PORT=8080
DATA_DIR=/data

LITESTREAM_ENABLED=true
LITESTREAM_DB_PATH=/data/data.db
LITESTREAM_CONFIG_TEMPLATE=/etc/litestream.yml.template
LITESTREAM_CONFIG_PATH=/etc/litestream.yml
LITESTREAM_REPLICA_PATH=pocketbase/data.db

LITESTREAM_BUCKET=
LITESTREAM_ENDPOINT=
LITESTREAM_REGION=
LITESTREAM_ACCESS_KEY_ID=
LITESTREAM_SECRET_ACCESS_KEY=
LITESTREAM_FORCE_PATH_STYLE=true

LITESTREAM_RESTORE_ON_START=false
```

## References

* PocketBase Documentation: https://pocketbase.io/docs/
* PocketBase Releases: https://github.com/pocketbase/pocketbase/releases
* Litestream Documentation: https://litestream.io/
* Railway Documentation: https://docs.railway.com/

## License

Use this template freely for personal projects, prototypes, internal tools, and production deployments.
