# <img src="site/camel/favicon.svg" width="56" valign="middle"> impacts-monitor-hpc

Status dashboard for climate impact projections running on Midway (RCC).

`collect_status.py` reads the projection outputs under `/project/cil`, Slurm and `rcchelp`, and writes `site/data/status.json`. `manifest.yml` sets what gets tracked. The page in `site/` reads the data from the `publish` branch, so new data shows up without a redeploy. `?source=local` reads `site/data` and `?source=mock` the mock data.

## Files

```
manifest.yml          what the dashboard tracks
collect_status.py     collector
run_monitor.sh        one run: collect and publish
publish_data.sh       pushes site/data to the publish branch
monitor_job.sbatch    hourly Slurm job
monitor_watchdog.sh   restarts the job if it stops
site/                 static site
```

## Midway

Clone in `/project/cil/home_dirs/scadavidsanchez/repos/impacts-monitor-hpc`.

`monitor_job.sbatch` runs every hour on the `cil` partition as `impacts-monitor`. Each run queues the next one, collects, and force-pushes `site/data` to `publish` as a single commit. Logs go to `logs/`. A failed run sends an email.

Pushes use a deploy key for this repo only, `~/.ssh/impacts_monitor_hpc_deploy`, through the host alias `github-impacts-monitor`.

`monitor_watchdog.sh` runs from crontab on midway3-login3 at :30 and resubmits the job if none is queued.

```
30 * * * * /bin/bash -l /project/cil/home_dirs/scadavidsanchez/repos/impacts-monitor-hpc/monitor_watchdog.sh >> /project/cil/home_dirs/scadavidsanchez/repos/impacts-monitor-hpc/logs/watchdog.log 2>&1
```

```
sbatch monitor_job.sbatch                              # start
bash -l run_monitor.sh                                 # one run by hand
squeue --me -n impacts-monitor -o "%.10i %.8T %.20S"   # check
tail -3 logs/watchdog.log
crontab -e                                             # stop: remove the watchdog line on midway3-login3
scancel --me -n impacts-monitor                        # then cancel the job
```

## Site

Vercel project `cil-projections`, https://cil-projections.vercel.app. Deploy from `site/` with `npx vercel --prod`, only when the page code changes.

## New projections

Everything goes in `manifest.yml`.

1. Sector under `sectors:` with its label, models, run types, output folder, folder layout, reference times and Slurm job names.
2. Files one unit writes under `files:`.
3. `scenarios:`, `gcms:` or `run_types:` if they change.

Local test:

```
python3 collect_status.py
cd site && python3 -m http.server 8000   # localhost:8000/?source=local
```

The next hourly run publishes it.
