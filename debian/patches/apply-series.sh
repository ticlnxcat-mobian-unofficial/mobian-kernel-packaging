#!/bin/bash

## Apply patches listed in the series file
#
## Version: 0.0.1
#
# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2026, Op Ticlnx. All rights reserved.

info() { echo "INFO: $*"; }
warn() { echo "WARN: $*"; }
error() { echo "ERROR: $*"; exit 1; }

patches_list_file="series"
LOG_FILE=apply-series-git-am.log
rm ${LOG_FILE}

[ -f "${patches_list_file}" ] || error "Series file missing"

while read -r patch_line; do
    echo "Patching: ${patch_line}"
    git am ${patch_line} | tee -a ${LOG_FILE} 2>&1
    exitcode=$?
    if [ "${exitcode}" -ne "0" ]; then
        # git am --abort
        echo ""
        echo ""
        echo ""
        error "Patch FAILED ${patch_line}"
        #warn "Patch FAILED ${patch_line}"
    fi
done < ${patches_list_file}
