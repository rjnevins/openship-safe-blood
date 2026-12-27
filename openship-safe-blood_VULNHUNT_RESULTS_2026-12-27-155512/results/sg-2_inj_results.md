# SG-2 INJ trace results — host verify

- SAFE (input #22): host validated by `validate_ssh_host` (no leading '-', no '@', no whitespace/control); passed as `${user}@${host}` single argv to ssh; no shell.
- SAFE (input #23): user validated by `validate_ssh_user`; passed as destination argv; no shell.
- SAFE (input #24): trust file path validated absolute, no NUL/newline/CR; passed as `-o UserKnownHostsFile=<path>` single argv; OpenSSH treats spaces as part of value, comma as list; no option injection.
- SAFE (input #25): port parsed u64 bounded 1..65535; passed as `-p` argv.
- SAFE (input #59): trust file path checked exists/read as UTF-8; no shell.
- SAFE (input #60): trust file content is pinned known_hosts input to ssh; no shell; empty file fails closed.
- SAFE (input #65): ssh stderr capped 8000 and returned in Blocked message; JSON encode escapes.
