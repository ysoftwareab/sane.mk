#!/usr/bin/env bats

setup() {
    cd "${BATS_TEST_DIRNAME}/.." || return 1
}


@test "make dist generates distribution artifacts" {
    run make dist
    [ "$status" -eq 0 ]
    [ -f dist/sane.mk ]
    [ -f dist/sane.light.mk ]
    [ -f dist/sane.std.mk ]
    [ -f dist/sane.extra.mk ]
    [ -f dist/sane.full.mk ]
    [ -f dist/sane.tf.mk ]
}


@test "dist/sane.light.mk works standalone" {
    run make -f dist/sane.light.mk help
    [ "$status" -eq 0 ]
    [[ "$output" == *"make all"* ]]

    run make -f dist/sane.light.mk all
    [ "$status" -eq 0 ]
}
