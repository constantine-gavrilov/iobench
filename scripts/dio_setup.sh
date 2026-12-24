#!/bin/bash

if [ $# -eq  0 ]; then
    LIST="nvme*n*"
    echo cd /sys/class/nvme-subsystem
    cd /sys/class/nvme-subsystem
    for i in *
    do
        if [ -e "$i/iopolicy" ]; then
              echo "echo  round-robin > $i/iopolicy"
              echo  round-robin > $i/iopolicy
        fi
    done
else
    LIST="$@"
fi

echo cd /sys/block
cd /sys/block


for i in ${LIST}
do
    if [ -e "$i/queue/scheduler" ]; then
        echo "echo none > $i/queue/scheduler"
        echo none > $i/queue/scheduler
    fi
done

for i in ${LIST}
do
    if [ -e "$i/queue/nomerges" ]; then
        echo "echo 2 > $i/queue/nomerges"
        echo 2 > $i/queue/nomerges
    fi
done

for i in ${LIST}
do
    if [ -e "$i/queue/read_ahead_kb" ]; then
        echo "echo 0 > $i/queue/read_ahead_kb"
        echo 0 > $i/queue/read_ahead_kb
    fi
done

for i in ${LIST}
do
    if [ -e "$i/queue/rq_affinity" ]; then
        echo "echo 2 > $i/queue/rq_affinity"
        echo 2 > $i/queue/rq_affinity
    fi
done
