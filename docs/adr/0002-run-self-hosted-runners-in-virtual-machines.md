# 0002. Run self-hosted runners in virtual machines

- Status: Accepted
- Date: 2026-12-26

## Context

`scripts/register-runners.sh` registered the Mac it ran on as a runner. UI tests would have taken over the mouse and keyboard of a Mac in use, and jobs would have had access to everything of its user. One of the repositories is public, so an approved pull request could have run its code there too.

## Decision

- Self-hosted runners run in virtual machines only, never directly on a Mac.
- Public and private repositories use separate virtual machines.
- The script checks that it runs in a virtual machine, and that the repositories in one call are all public or all private. It stops otherwise.

## Consequences

- A Mac runs at most two macOS virtual machines at once, which limits how many jobs run in parallel.
- Each virtual machine needs its own Xcode, disk space, and memory.
- The script can't see runners from earlier calls. Whoever registers more runners in a virtual machine checks that they fit together.
