#!/bin/bash -l
# Hourly check from crontab on a login node (midway3-login3): if no
# impacts-monitor run is queued or running, submit one, which starts the
# hourly chain again. Each line names the node it ran on.
# Install and stop: see "Watchdog" in the README.
set -uo pipefail

MONITOR_DIR="/project/cil/home_dirs/scadavidsanchez/repos/impacts-monitor-hpc"
JOB_NAME="impacts-monitor"
stamp="$(date '+%Y-%m-%d %H:%M:%S') $(hostname -s)"

if ! jobs=$(squeue -h --me -n "$JOB_NAME" -o "%i %T %S"); then
    echo "$stamp could not read squeue, nothing done"
    exit 1
fi
if [ -n "$jobs" ]; then
    echo "$stamp ok: $(echo "$jobs" | tr '\n' ';')"
    exit 0
fi
echo "$stamp no $JOB_NAME run queued or running, submitting one"
mkdir -p "$MONITOR_DIR/logs"
sbatch "$MONITOR_DIR/monitor_job.sbatch"
