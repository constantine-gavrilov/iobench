#!/bin/bash

BS_LIST="4 8 16 32 64 128 256"
TIME="30"
CMD="./iobench -cpuset 0-63 -engine aio_linux"
DEVS=""

function choose_qs_list()
{
    local BS=$1
    case ${BS} in
        4) echo "4 8 16 32 64 128 256";;
        8) echo "4 8 16 32 64 128";;
        16) echo "1 2 4 8 16 32 64";;
        32) echo "1 2 4 8 16 32 64";;
        64) echo "1 2 4 8 16 32";;
        128) echo "1 2 4 8 16";;
        256) echo "1 2 4 8";;
        *) echo "4 8 16 32 64 128 256";;
    esac
}

function run_block_size()
{
    local QS_LIST=""
    local BS="$1"
    local qs=""
    local extra=""
    local res=""
    QS_LIST=$(choose_qs_list ${BS})
    for qs in ${QS_LIST}
    do
        echo -n "${BS}k@qs${qs}: "
        rm -f out
        ${CMD} -bs $[${BS} << 10] -qs ${qs} ${extra} -t ${TIME} ${DEVS} >&out
	res=$(tail -1 out | awk '{print $3, $5, $7, $4, $6, $10}')
        echo ${res}
    done
}

function run_block_sizes()
{
    local bs=""
    for bs in ${BS_LIST}
    do
        run_block_size ${bs}
    done  
}

ARGS="$@"
DEVS=$(echo ${ARGS} | tr ' ' '\n' | grep -E '^/dev' | tr '\n' ' ')
ARGS=$(echo ${ARGS} | tr ' ' '\n' | grep -vE '^/dev' | grep -vE '^-t|^-cpuset' | tr '\n' ' ')
CMD="${CMD} ${ARGS}"

run_block_sizes
