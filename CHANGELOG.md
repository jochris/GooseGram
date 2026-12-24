# Changelog

All notable changes to GooseGram are documented in this file.

The format follows Keep a Changelog, and GooseGram uses semantic
versioning.

## [Unreleased]

## [1.0.1] - 2026-12-24

### Changed

- The HTTP transport now reuses one keep-alive connection per host
  for sequential calls, so long polling and the reply that follows
  it share a single TCP and TLS handshake instead of paying both on
  every Bot API call. Responses are framed by content length or
  chunked encoding, pooled connections idle for over 50 seconds or
  closed by the server are detected before writing and replaced,
  and sockets use TCP_NODELAY with quick acknowledgements.
- A request that was written but received no complete response is
  no longer retried automatically, so reconnect and retry logic
  cannot duplicate a non-idempotent send. Requests that provably
  never left the client, and idempotent downloads, still reconnect
  and retry as before.
- `logOut` and `close` now also drop the pooled connection.
- Added a keep-alive HTTP mock test covering connection reuse,
  chunked responses, and reconnect after a server close, plus a
  sequential-request benchmark against the local mock server.

## [1.0.0] - 2026-12-24

### Added

- Initial Telegram Bot API library for the Goose language, the
  Telegram companion of goose-wa.
- Bot client with token validation, environment loading and
  configurable host, port, TLS, timeout, retries and poll timeout.
- Structured Telegram errors with kinds, error codes, 429
  `retry_after` and `migrate_to_chat_id`, plus automatic retry with
  exponential backoff for transient failures.
- Long polling `getUpdates` with offset tracking and allowed-updates
  filtering, webhook set, delete and info with certificate upload and
  secret token support, and webhook body parsing with secret
  comparison.
- Send, reply, edit, delete, forward and copy messages, chat action,
  dice, location, venue, contact, poll and message reactions.
- Photo, video, animation, audio, voice, document, sticker and video
  note sends by file id or URL, by uploaded bytes and by local file
  path, media groups of 2 to 10 items, message media editing and
  user profile photos.
- Inline keyboard, reply keyboard, remove keyboard and force reply
  builders, callback query answers, inline query article results and
  web app query answers.
- Chat information, member count, member and administrator listing,
  ban, unban, restrict, promote, custom administrator titles, sender
  chat bans, chat permissions, invite links, join request approval,
  chat title, description, photo and sticker set.
- Pin, unpin and unpin all messages.
- `getFile` with download to memory or disk under the Bot API 20 MB
  limit.
- Bot commands with scopes, bot name, description and short
  description, chat menu button and default administrator rights.
- Typed Update, Message, User, Chat, CallbackQuery and media parsers
  with fixed-size fields and UTF-8 safe truncation.
- HTTPS transport over OpenSSL with SNI, certificate verification,
  socket timeouts, chunked bodies, GET redirects and HTTP proxy
  CONNECT support.
- In-process mock transport with a request recorder for testing bots
  without Telegram, a local HTTP mock server test, and unit tests for
  configuration, errors, types, keyboards and parsing.
- Examples per topic: basic, polling, webhook, message, media,
  keyboard, group and file.

### Notes

- Version 1.0.0 is the initial release. It has not been live-tested
  against Telegram yet; the first run needs a bot token from
  BotFather.
