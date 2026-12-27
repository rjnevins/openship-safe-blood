# SG-2 NAV trace results — host verify

- SAFE (input #22): host validation rejects option injection; pinned trust required.
- SAFE (input #23): user validation rejects option injection.
- SAFE (input #24): trust file must exist and be non-empty; fail-closed.
- SAFE (input #25): port bounded; no auth bypass.
- SAFE (input #59): trust path checked; fail-closed.
- SAFE (input #60): trust content read; pinned trust; no auth bypass.
- SAFE (input #65): ssh failure returns Blocked; fail-closed.
