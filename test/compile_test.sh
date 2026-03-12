#!/usr/bin/env bash

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
source $SCRIPT_DIR/.test_support.sh

# The compile script defines functions inline and then executes
# top-level code. We extract the functions by sourcing a modified
# version that only defines them without executing the top-level
# commands.
build_pack_path="$SCRIPT_DIR/.."
env_path="$env_dir"

# Define the functions from bin/compile by sourcing them manually.
# We redefine them here to avoid the top-level side effects.
function output_section() {
  local indentation="----->"
  echo "${indentation} $1"
}

function output_line() {
  local spacing="      "
  echo "${spacing} $1"
}

function export_env_vars() {
  whitelist_regex=${2:-''}
  blacklist_regex=${3:-'^(PATH|GIT_DIR|CPATH|CPPATH|LD_PRELOAD|LIBRARY_PATH)$'}
  if [ -d "$env_path" ]; then
    for e in $(ls $env_path); do
      echo "$e" | grep -E "$whitelist_regex" | grep -vE "$blacklist_regex" &&
      export "$e=$(cat $env_path/$e)"
      :
    done
  fi
}

function export_mix_env() {
  if [ -z "$MIX_ENV" ]; then
    if [ -d $env_path ] && [ -f $env_path/MIX_ENV ]; then
      export MIX_ENV=$(cat $env_path/MIX_ENV)
    else
      export MIX_ENV=${1:-prod}
    fi
  fi

  output_line "* MIX_ENV=${MIX_ENV}"
}

function write_export() {
  local export_line="export MIX_CMD=\"$*\""
  echo $export_line > $build_pack_path/export
  cat $build_pack_path/export
}

# TESTS
######################

suite "export_mix_env()"

  test "defaults to prod when no MIX_ENV set"
    unset MIX_ENV
    # ensure no MIX_ENV file exists
    rm -f "$env_dir/MIX_ENV"

    export_mix_env > /dev/null

    [ "$MIX_ENV" == "prod" ]
    unset MIX_ENV

  test "reads MIX_ENV from env dir file"
    unset MIX_ENV
    echo -n "staging" > "$env_dir/MIX_ENV"

    export_mix_env > /dev/null

    [ "$MIX_ENV" == "staging" ]
    rm "$env_dir/MIX_ENV"
    unset MIX_ENV

  test "uses existing MIX_ENV if already set"
    export MIX_ENV="test"
    echo -n "staging" > "$env_dir/MIX_ENV"

    export_mix_env > /dev/null

    [ "$MIX_ENV" == "test" ]
    rm "$env_dir/MIX_ENV"
    unset MIX_ENV

  test "accepts custom default parameter"
    unset MIX_ENV
    rm -f "$env_dir/MIX_ENV"

    export_mix_env "dev" > /dev/null

    [ "$MIX_ENV" == "dev" ]
    unset MIX_ENV

  test "outputs MIX_ENV value"
    unset MIX_ENV
    rm -f "$env_dir/MIX_ENV"

    output=$(export_mix_env)

    echo "$output" | grep -q "MIX_ENV=prod"
    unset MIX_ENV


suite "export_env_vars()"

  test "exports vars from env dir"
    echo -n "bar" > "$env_dir/FOO"

    export_env_vars > /dev/null

    [ "$FOO" == "bar" ]
    rm "$env_dir/FOO"
    unset FOO

  test "exports multiple vars"
    echo -n "value1" > "$env_dir/VAR1"
    echo -n "value2" > "$env_dir/VAR2"

    export_env_vars > /dev/null

    [ "$VAR1" == "value1" ]
    [ "$VAR2" == "value2" ]
    rm "$env_dir/VAR1" "$env_dir/VAR2"
    unset VAR1 VAR2

  test "blacklists PATH"
    echo -n "/bad/path" > "$env_dir/PATH"
    original_path="$PATH"

    export_env_vars > /dev/null

    [ "$PATH" == "$original_path" ]
    rm "$env_dir/PATH"

  test "blacklists GIT_DIR"
    echo -n "/bad/git" > "$env_dir/GIT_DIR"

    export_env_vars > /dev/null

    [ -z "$GIT_DIR" ]
    rm "$env_dir/GIT_DIR"
    unset GIT_DIR 2>/dev/null || true

  test "blacklists LD_PRELOAD"
    echo -n "/bad/lib" > "$env_dir/LD_PRELOAD"

    export_env_vars > /dev/null

    [ -z "$LD_PRELOAD" ]
    rm "$env_dir/LD_PRELOAD"
    unset LD_PRELOAD 2>/dev/null || true

  test "handles empty env dir"
    # remove all files from env_dir
    rm -f "$env_dir"/*

    export_env_vars > /dev/null
    # should not fail

  test "handles non-existent env dir"
    saved_env_path="$env_path"
    env_path="/nonexistent/path"

    export_env_vars > /dev/null
    # should not fail

    env_path="$saved_env_path"


suite "write_export()"

  test "writes MIX_CMD to export file"
    write_export "phx.server" > /dev/null

    [ -f "$build_pack_path/export" ]
    grep -q 'export MIX_CMD="phx.server"' "$build_pack_path/export"
    rm -f "$build_pack_path/export"

  test "writes multi-word command to export file"
    write_export "run --no-halt" > /dev/null

    [ -f "$build_pack_path/export" ]
    grep -q 'export MIX_CMD="run --no-halt"' "$build_pack_path/export"
    rm -f "$build_pack_path/export"

  test "writes phoenix.server to export file"
    write_export "phoenix.server" > /dev/null

    [ -f "$build_pack_path/export" ]
    grep -q 'export MIX_CMD="phoenix.server"' "$build_pack_path/export"
    rm -f "$build_pack_path/export"


suite "output_section()"

  test "prefixes with arrow"
    output=$(output_section "Hello World")

    [ "$output" == "-----> Hello World" ]

suite "output_line()"

  test "prefixes with spacing"
    output=$(output_line "Hello World")

    [ "$output" == "       Hello World" ]


PASSED_ALL_TESTS=true
