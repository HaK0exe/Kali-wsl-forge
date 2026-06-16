#!/usr/bin/env bats

@test "install entrypoint parses" {
  bash -n install.sh
}
