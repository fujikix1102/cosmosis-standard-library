#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$repo_root"

fetch_archive() {
    local archive="$1"
    local url="$2"
    if [[ -s "$archive" ]] && tar -tzf "$archive" >/dev/null 2>&1; then
        return
    fi
    curl --fail --location --retry 3 --retry-all-errors \
        --output "${archive}.part" "$url"
    tar -tzf "${archive}.part" >/dev/null
    mv "${archive}.part" "$archive"
}

fetch_archive COM_Likelihood_Data-baseline_R3.00.tar.gz \
    https://portal.nersc.gov/cfs/lsst/zuntz/planck/COM_Likelihood_Data-baseline_R3.00.tar.gz
fetch_archive wmap_likelihood_full_v5.tar.gz \
    https://lambda.gsfc.nasa.gov/data/map/dr5/dcp/likelihood/wmap_likelihood_full_v5.tar.gz
fetch_archive ACT_dr6_likelihood_v1.1.tgz \
    https://lambda.gsfc.nasa.gov/data/suborbital/ACT/ACT_dr6/likelihood/data/ACT_dr6_likelihood_v1.1.tgz

mkdir -p likelihood/wmap9/data likelihood/planck2018 likelihood/act-dr6-lens/data
tar -xzf wmap_likelihood_full_v5.tar.gz -C likelihood/wmap9/data
mv likelihood/wmap9/data/wmap_likelihood_v5/data/* likelihood/wmap9/data/
tar -xzf COM_Likelihood_Data-baseline_R3.00.tar.gz -C likelihood/planck2018
tar -xzf ACT_dr6_likelihood_v1.1.tgz -C likelihood/act-dr6-lens/data

test -e likelihood/wmap9/data/lowlP/mask_r3_p06_jarosik.fits
test -e likelihood/planck2018/baseline/plc_3.0/hi_l/plik_lite/plik_lite_v22_TT.clik
test -e likelihood/act-dr6-lens/data/v1.1/covmat_act.txt
