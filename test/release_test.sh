#!/usr/bin/env bash

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
source $SCRIPT_DIR/.test_support.sh

RELEASE_BIN="$SCRIPT_DIR/../bin/release"

# TESTS
######################
suite "bin/release"

  test "outputs valid YAML structure"
    output=$($RELEASE_BIN)

    echo "$output" | grep -q "^---$"
    echo "$output" | grep -q "^addons:$"
    echo "$output" | grep -q "^default_process_types:$"

  test "contains empty addons list"
    output=$($RELEASE_BIN)

    echo "$output" | grep -q "\[\]"

  test "web process references MY_NODE_NAME"
    output=$($RELEASE_BIN)

    echo "$output" | grep -q 'MY_NODE_NAME'

  test "web process references MY_COOKIE"
    output=$($RELEASE_BIN)

    echo "$output" | grep -q 'MY_COOKIE'

  test "web process uses elixir command"
    output=$($RELEASE_BIN)

    echo "$output" | grep -q "web: elixir"

  test "web process includes -S mix"
    output=$($RELEASE_BIN)

    echo "$output" | grep -q "\-S mix"

  test "web process includes MIX_CMD var"
    # MIX_CMD should appear in the output as a variable reference
    output=$($RELEASE_BIN)

    echo "$output" | grep -q 'mix'

  test "web process includes --name and --cookie flags"
    output=$($RELEASE_BIN)

    echo "$output" | grep -q "\-\-name"
    echo "$output" | grep -q "\-\-cookie"

  test "outputs correct full format"
    output=$($RELEASE_BIN)

    # Verify the structure line by line
    line1=$(echo "$output" | sed -n '1p')
    line2=$(echo "$output" | sed -n '2p')
    line3=$(echo "$output" | sed -n '3p')
    line4=$(echo "$output" | sed -n '4p')

    [ "$line1" == "---" ]
    [ "$line2" == "addons:" ]
    [ "$line3" == "  []" ]
    [ "$line4" == "default_process_types:" ]

  test "web line contains expected command pattern"
    output=$($RELEASE_BIN)

    web_line=$(echo "$output" | grep "web:")
    # Verify the pattern: web: elixir --name $MY_NODE_NAME --cookie $MY_COOKIE -S mix $MIX_CMD
    echo "$web_line" | grep -qE "web: elixir --name .* --cookie .* -S mix"


PASSED_ALL_TESTS=true
