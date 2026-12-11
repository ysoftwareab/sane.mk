#!/usr/bin/env bats

setup() {
    cd "${BATS_TEST_DIRNAME}/.." || return 1
    [ -z "$(command -v mise)" ] && skip "mise is not installed"
    [ -e mise.toml ] && skip "mise.toml already exists in the repo"
    printf '[tools]\nnode = "lts"\n' > mise.toml
}


teardown() {
    rm -f mise.toml
}


@test "make warns when the mise config is not trusted" {
    run make help
    [ "$status" -eq 0 ]
    [[ "$output" == *"mise config is not trusted"* ]]
}


@test "make does not warn when the mise config is trusted" {
    export MISE_TRUSTED_CONFIG_PATHS="${PWD}"
    run make help
    [ "$status" -eq 0 ]
    [[ "$output" != *"mise config is not trusted"* ]]
}
