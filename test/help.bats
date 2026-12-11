#!/usr/bin/env bats

setup() {
    cd "${BATS_TEST_DIRNAME}/.." || return 1
}


@test "make help succeeds and shows main targets" {
    run make help
    [ "$status" -eq 0 ]
    [[ "$output" == *"Main targets:"* ]]
}


@test "make help hides targets listed in HELP_HIDE" {
    run make HELP_HIDE="version" help
    [ "$status" -eq 0 ]
    [[ "$output" != *"  version "* ]]
    [[ "$output" == *"Main targets:"* ]]
}


@test "make help/all still shows targets listed in HELP_HIDE" {
    run make HELP_HIDE="version" help/all
    [ "$status" -eq 0 ]
    [[ "$output" == *"  version "* ]]
}


@test "make help/all lists targets, not the lazy variables" {
    run make help/all
    [ "$status" -eq 0 ]
    [[ "$output" != *"  ACTIONLINT "* ]]
}


@test "make help/vars succeeds and shows variables" {
    run make help/vars
    [ "$status" -eq 0 ]
    [[ "$output" =~ ACTIONLINT[[:space:]]+tpl\.extra/check\.actionlint\.inc\.mk ]]
    [[ "$output" != *"Makefile.lazy"* ]]
}


@test "make help/all succeeds and shows all targets" {
    run make help/all
    [ "$status" -eq 0 ]
    [[ "$output" == *"Available targets:"* ]]
}
