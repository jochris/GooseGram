# Changelog

All notable changes to GooseGram are documented in this file.

The format follows Keep a Changelog, and GooseGram uses semantic
versioning.

## [Unreleased]

## [1.2.0] - 2026-12-25

### Added

- Payments: `send_invoice` and `create_invoice_link` with
  `LabeledPrice` and `InvoiceOptions` for tips, provider data,
  photo, buyer detail requests and flexible shipping, plus
  `answer_shipping_query` and `answer_pre_checkout_query` with ok
  and error shortcuts. Telegram Stars invoices in `XTR` are
  validated to carry exactly one price, and subscription invoice
  links must use the 2592000 second period with `XTR`.
  `refund_star_payment` and `get_star_transactions` cover Star
  refunds and transaction history with typed source and receiver
  partners.
- Games: `send_game`, `set_game_score` for chat messages,
  `set_inline_game_score` for inline messages, and
  `get_game_high_scores` with `get_inline_game_high_scores`.
  `callback_is_game` tells a game callback query apart from a data
  callback.
- Stories: `post_story`, `edit_story`, `repost_story` and
  `delete_story` for business connections, with photo and video
  content by file id or URL, by local file path, or by uploaded
  bytes through `post_story_upload` and `edit_story_upload`.
  Location, suggested reaction, link and unique gift story areas
  have constructors, and the active period is validated against
  the four Bot API values before sending.
- Forum topics: `create_forum_topic`, `edit_forum_topic` with an
  explicit clear for the custom emoji icon, close, reopen, delete
  and unpin-all for topics, plus edit, close, reopen, hide,
  unhide and unpin-all for the general topic.
- Message parsing covers invoice, successful and refunded
  payment, game, forum topic created, edited, closed and
  reopened, and general forum topic hidden and unhidden payloads,
  with `is_topic_message` and `message_thread_id` on messages and
  reply levels. `parse_invoice`, `parse_game`, `parse_story` and
  `parse_forum_topic` parse the standalone objects.
- Payment, game, story and forum examples, and a stage 2 test
  covering invoice and shipping JSON, Stars validation, game
  scores, story uploads and areas, forum topic calls and the new
  message payloads against the mock transport.

## [1.1.0] - 2026-12-25

### Added

- Media groups can upload fresh files through `attach://`
  references: `input_photo_file`, `input_video_file`,
  `input_audio_file` and `input_document_file` items are read from
  disk by `send_media_group`, and the `MediaGroupUploads` builder
  with `send_media_group_uploads` sends in-memory bytes. Photo and
  video can mix, audio groups only with audio and documents only
  with documents, matching Bot API album rules. Thumbnails can be
  uploaded the same way, and `edit_message_media` accepts a local
  file path too.
- Inline query results cover every Bot API shape: article, photo,
  gif, mpeg4 gif, video, audio, voice, document, location, venue,
  contact, game and sticker, plus cached photo, gif, mpeg4 gif,
  video, audio, voice, document and sticker variants, each with a
  constructor. Captions, reply markup and text, location, venue or
  contact input message content can be attached, and
  `answer_inline_query` validates required fields, unique ids and
  the 50 result limit before sending.
- Replied-to messages are parsed into a nested reply chain:
  `Message.reply_chain` holds up to `MAX_REPLY_DEPTH` (4) levels of
  `ReplyMessage` with text, caption, sender, chat and media, and
  `reply_truncated` marks deeper chains. `message_reply` returns
  the first level.
- Reaction, business, boost and paid media updates parse into typed
  payloads: `message_reaction`, `message_reaction_count`,
  `business_connection`, `business_message`,
  `edited_business_message`, `deleted_business_messages`,
  `chat_boost`, `removed_chat_boost`, `purchased_paid_media`, plus
  `shipping_query` and `pre_checkout_query`. Business messages keep
  filling the plain message fields for compatibility, and messages
  expose `business_connection_id`, `sender_business_bot` and
  `is_from_offline`.
- Album and inline examples, and a stage 1 test covering inline
  result JSON, media group uploads, reply chains and the new update
  payloads against the mock transport.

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
