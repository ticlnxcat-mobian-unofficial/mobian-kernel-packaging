#!/bin/bash

## Generate series file from array defined dirs (categories)
#
## Version: 0.0.1
#
# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2026, Op Ticlnx. All rights reserved.

info() { echo "INFO: $*"; }
warn() { echo "WARN: $*"; }
error() { echo "ERROR: $*"; exit 1; }

# Change to production dir if exist.
# Otherwise keep in the current dir
[ -d "production" ] && cd production

# Configure chipset var
chipset="$1"
[ -z "${chipset}" ] && warn "Missing chipset codename string as first script argument"

patch_categories_empty_removed=()
patch_categories=( "debian-packaging" "${chipset}-pmos" "${chipset}-mainlining" "${chipset}-mobian" "debian" "mobian" )
for patch_category in ${patch_categories[@]}; do
    if [ -n "${patch_category}" ]; then
        patch_categories_empty_removed+=( "${patch_category}" )
    fi
done

printf 'DEBUG: Final categories: %s\n' ${patch_categories_empty_removed[@]}


# Clean previous series file
[ -f "series" ] && rm series

# Generate series
for patch_category in "${patch_categories_empty_removed[@]}"; do
    if [ -d "${patch_category}" ]; then
        if ls ${patch_category}/*.patch >/dev/null 2>&1; then
            info "Adding '${patch_category}' patches to series file..."
            find ./${patch_category} \
                -name "*.patch" \
		| sort \
		| sed 's|\./||g' \
		>> series
	else
	    warn "No patches found in '${patch_category}' dir"
	fi
    else
        warn "No '${patch_category}' patches dir found"
    fi
done
