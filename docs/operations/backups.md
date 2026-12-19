# Backups, restore drill and monitoring

## What runs

- **Nightly database dump**: `Backups::DatabaseDumpJob` runs at 03:00 Riyadh time (`config/recurring.yml`,
  job role). It runs `pg_dump --format=custom` on the primary database and uploads it to the
  backups bucket (`BACKUP_BUCKET`, default `fina-shop-backups`) as
  `backups/fina_shop_production/<UTC timestamp>.dump`.
- **Retention**: set a lifecycle rule on the backups bucket (R2 → bucket → Settings → Object lifecycle):
  delete objects under `backups/` after 30 days.
- **Uploads** (product images, logos, receipts) live in the R2 uploads bucket. Turn on R2 bucket
  versioning or a scheduled bucket copy if you need point-in-time recovery for them.
- The cache, queue and cable databases are disposable and aren't backed up.

Run a dump by hand: `kamal app exec --roles job "bin/rails backups:dump"`.

## Restore drill (monthly)

1. Find the latest key in the backups bucket (R2 dashboard, or `aws s3 ls --endpoint-url $S3_ENDPOINT s3://fina-shop-backups/backups/fina_shop_production/`).
2. Restore into a scratch database on the server (never the live one: the task refuses):
   `kamal app exec --roles job "bin/rails backups:restore[backups/fina_shop_production/<timestamp>.dump,fina_restore_check]"`
3. Check it: `kamal accessory exec db "psql -U postgres -d fina_restore_check -c 'select count(*) from stores; select count(*) from orders; select count(*) from pg_policies;'"`
   (`pg_policies` should be 14: the row-level security policies.)
4. Drop it: `kamal accessory exec db "dropdb -U postgres fina_restore_check"`.

The same drill runs in the test suite (`test/jobs/backups/database_dump_job_test.rb`).

## Real disaster recovery

1. Stop the app: `kamal app stop`.
2. Restore the latest dump into a new database, check it as above.
3. Swap names in psql as `postgres`: rename `fina_shop_production` to `fina_shop_production_old`, then the restored database to `fina_shop_production`, and `ALTER DATABASE fina_shop_production OWNER TO fina_shop`.
4. `kamal app boot`, check `/up` and the admin, then drop the old database once you're sure.

## Monitoring

- **Errors**: set `SENTRY_DSN` (add it to `env.secret` in `config/deploy.yml` and `.kamal/secrets`).
  Unhandled web and job exceptions are reported without buyer personal data.
- **Uptime**: point an external monitor (e.g. Better Stack, UptimeRobot) at `https://fina.shop/up`
  and at a demo storefront.
- **Jobs**: failed Solid Queue jobs stay in `solid_queue_failed_executions`; POS deliveries that keep
  failing show on each store's "Fina POS sync" page.
