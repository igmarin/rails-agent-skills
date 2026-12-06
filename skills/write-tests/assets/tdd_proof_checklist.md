# TDD Proof Checklist

Use this checklist when writing or reviewing specs for new behavior.

- [ ] State the selected spec type and why it is the smallest strong boundary.
- [ ] Show the exact spec file path.
- [ ] Write the first failing example before implementation.
- [ ] Run the focused spec command.
- [ ] Record the actual RED failure class and message. Confirm that the failure demonstrates the missing behavior. Report setup errors as blockers.
- [ ] Implement only the minimal behavior needed.
- [ ] Re-run the same focused spec and confirm GREEN.
- [ ] Run the full relevant spec file.
- [ ] Run the broader suite when available and record its actual result, including failures or pending examples.
- [ ] For each unrun check, record the intended command and the blocker. Use only captured terminal output as evidence.
- [ ] Scan example descriptions for `and`; split any multi-behavior examples.
- [ ] Wrap related assertions in `aggregate_failures` so the artifact demonstrates all related expectations.
- [ ] Confirm time-dependent assertions use `travel_to` or `freeze_time`.
