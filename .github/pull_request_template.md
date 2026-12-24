## Summary

Describe the change and why it is needed.

## Type of change

- [ ] Bug fix
- [ ] New feature
- [ ] Documentation
- [ ] Refactor
- [ ] Test

## Checklist

- [ ] `goose format --check .` passes
- [ ] `goose check goosegram.goose` passes with no warnings
- [ ] Examples and tests still check with no warnings
- [ ] Tests pass, including the HTTP mock test when transport changed
- [ ] New code is in a new file per topic, under 1000 lines, without
      code comments
- [ ] README line references updated if functions moved
- [ ] CHANGELOG updated under Unreleased
- [ ] No bot token or other secret is included

## Live testing

State honestly what was verified: unit tests, mock transport, local
HTTP mock, or a live Telegram bot. Name the Bot API methods exercised
live, if any.
