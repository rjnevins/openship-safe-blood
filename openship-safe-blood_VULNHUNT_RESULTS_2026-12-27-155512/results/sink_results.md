# Sink-driven audit results

## Process execution sinks

- `run_command` (`openship-cli/main.blood:208-216`) — deploy path validates `program`/`args` via `validate_command`; wrapper shell bypass candidate CANDIDATE (input #18/#19) -> VULN-003.
- `rollback_app` (`openship-cli/main.blood:639-665`) — retained `target.program`/`target.args` reached `run_command` without validation; CANDIDATE (input #34/#35) -> VULN-002.
- `health_app` curl (`openship-cli/main.blood:715-727`) — URL validated and passed as single argv; SAFE.
- `host_verify` ssh (`openship-cli/main.blood:806-831`) — host/user/trust path validated; fixed options; SAFE.

## Filesystem sinks

- `load_registry` (`openship-store/store.blood:14-26`) — local state path; JSON decode; no traversal sink.
- `save_registry` (`openship-store/store.blood:28-36`) — local state path; atomic write_text; no shell.
- trust file exists/read (`openship-cli/main.blood:798-802`) — absolute path, fail-closed; SAFE.

## JSON/base64/FFI sinks

- `std.json.decode` registry (`openship-store/store.blood:26`) — decoded fields flow to gates/commands; candidates #33/#34/#35/#36/#37.
- `std.json.encode` outputs (`openship-cli/main.blood:868,900,907,916,925,937,950,959,967,977`) — escapes strings; SAFE.
- `base64_decode_vec` signature/key (`openship-core/rules.blood:281-282`) — length checked; SAFE.
- OpenSSL ML-DSA-65 FFI (`openship-pqc/lib.blood:30-44`) — fixed-size buffers, status checks; SAFE.

## Date/numeric sinks

- `std.time.add_days` (`openship-cli/main.blood:542`) — registry cadence unvalidated; CANDIDATE (input #33) -> VULN-001.
- `std.time.parse_date` (`openship-core/rules.blood:144,337-338`; `openship-cli/main.blood:541`) — errors caught; SAFE.
- `std.num.parse_u64/i64` (`openship-cli/main.blood:257,269,281,733`) — overflow caught; SAFE.
