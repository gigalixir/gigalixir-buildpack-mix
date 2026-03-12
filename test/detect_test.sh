#!/usr/bin/env bash

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
source $SCRIPT_DIR/.test_support.sh

DETECT_BIN="$SCRIPT_DIR/../bin/detect"

# TESTS
######################
suite "bin/detect"

  test "exits 0 and prints Mix when mix.exs exists"
    touch "${build_dir}/mix.exs"

    output=$($DETECT_BIN "$build_dir")
    [ $? -eq 0 ]
    [ "$output" == "Mix" ]

    rm "${build_dir}/mix.exs"

  test "exits 1 when mix.exs does not exist"
    set +e
    $DETECT_BIN "$build_dir" > /dev/null 2>&1
    result=$?
    set -e

    [ $result -eq 1 ]

  test "exits 1 for empty directory"
    empty_dir=$(mktemp -d -t detect_empty_XXXXXXXXXX)

    set +e
    $DETECT_BIN "$empty_dir" > /dev/null 2>&1
    result=$?
    set -e

    [ $result -eq 1 ]
    rm -rf "$empty_dir"

  test "exits 0 when mix.exs exists among other files"
    touch "${build_dir}/mix.exs"
    touch "${build_dir}/mix.lock"
    touch "${build_dir}/config.exs"

    output=$($DETECT_BIN "$build_dir")
    [ $? -eq 0 ]
    [ "$output" == "Mix" ]

    rm "${build_dir}/mix.exs" "${build_dir}/mix.lock" "${build_dir}/config.exs"


PASSED_ALL_TESTS=true
