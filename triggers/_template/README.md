# Trigger: <source name> — status: UNTESTED | TESTED (brand/model, HA version)

**What it detects with:** (NVR / camera / integration / other)

**Requirements:** (integration, add-on, firmware...)

## Setup
1. ...

## Adapter YAML
The adapter's only job: turn on `input_boolean.motion_<camera>` when motion happens,
and turn it off again (30 s hold + `mode: restart` is the convention).

## Gotchas
- ...
