#!/usr/bin/env bash

REPO_NAME="gigalixir-buildpack-mix"
source "$(dirname "${BASH_SOURCE[0]}")/test_framework.sh"

buildpack_dir=$(cd $(dirname $0)/.. && pwd)

# create directories for test
build_dir=${TEST_DIR}/build_dir
cache_dir=${TEST_DIR}/cache_dir
env_dir=${TEST_DIR}/env_dir
mkdir -p ${build_dir} ${cache_dir} ${env_dir}
