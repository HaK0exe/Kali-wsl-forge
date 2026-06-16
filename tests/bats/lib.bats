#!/usr/bin/env bats

@test "libraries parse" {
  bash -n lib/log.sh lib/os.sh lib/fs.sh lib/backup.sh lib/apt.sh lib/prompt.sh
}
