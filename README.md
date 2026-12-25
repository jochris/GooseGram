# GooseGram

[![CI](https://github.com/jochris/GooseGram/actions/workflows/ci.yml/badge.svg)](https://github.com/jochris/GooseGram/actions/workflows/ci.yml)

GooseGram is a Telegram Bot API library for the
[Goose](https://github.com/aardappel/goose) programming language, the
Telegram companion of
[goose-wa](https://github.com/jochris/goose-wa). It talks to the
official Bot API over HTTPS with a small typed client: long polling or
webhooks, messages and media, inline and reply keyboards, callback
answers, group administration, payments, games, stories, forum
topics, file downloads, and structured Telegram errors with automatic
retry, including 429 `retry_after` handling.

Status: **version 1.2.0**. The 1.0 line was live-tested against
Telegram in private chat and in a group, including media sends,
keyboards, polls, reactions, pins, invite links and chat
administration, and the 1.1.0 media group upload path was
live-proven with an album delivered to the owner on 2026-12-25.
The 1.2.0 payments, games, stories and forum topics additions are
covered by unit tests and the in-process mock transport and have
not had a live pass yet. Nothing here needs a user account or
MTProto; a bot token from BotFather is enough.

## Contents

- [Features](#features)
- [Requirements](#requirements)
- [Install](#install)
- [Quickstart](#quickstart)
- [Concepts](#concepts)
- [API reference](#api-reference)
- [Project structure](#project-structure)
- [Examples](#examples)
- [Tests](#tests)
- [Protocol notes](#protocol-notes)
- [Limitations](#limitations)
- [Security notes](#security-notes)
- [Development](#development)

## Features

| Area | Status |
| --- | --- |
| Bot client with token validation and environment loading | Mock-tested |
| Configurable host, port, TLS, timeout, retries and poll timeout | Unit-tested |
| Structured Telegram errors with 429 `retry_after` and `migrate_to_chat_id` | Unit-tested |
| Automatic retry with exponential backoff for transient failures | Mock-tested |
| Keep-alive connection reuse with safe reconnect | HTTP mock-tested |
| `getMe`, `logOut`, `close` | Mock-tested |
| Long polling `getUpdates` with offset tracking | Mock-tested |
| Webhook set, delete and info, plus secret comparison | Mock-tested |
| Send, reply, edit, delete, forward and copy messages | Mock-tested |
| Photo, video, animation, audio, voice, document, sticker and video note | Mock-tested |
| Media upload by bytes or file path, multipart encoded | HTTP mock-tested |
| Media groups of 2 to 10 items by file id, URL or fresh upload | Mock-tested |
| Inline keyboard, reply keyboard, remove keyboard and force reply | Unit-tested |
| Callback query answers, inline query answers, web app answers | Mock-tested |
| Chat action, dice, location, venue, contact and poll | Implemented, parser-tested |
| `getChat`, member count, member and administrators | Mock-tested |
| Ban, unban, restrict, promote and custom administrator title | Mock-tested |
| Pin, unpin and unpin all messages | Mock-tested |
| Invite links and join request approval | Mock-tested |
| Chat title, description, photo and sticker set | Implemented |
| `getFile` and file download to memory or disk | HTTP mock-tested |
| Bot commands, name, description, menu button and default rights | Mock-tested |
| Typed Update, Message, User, Chat and CallbackQuery parsing | Unit-tested |
| Inline results: article, media, location, venue, contact, game, cached | Mock-tested |
| Nested reply chain parsing, up to 4 levels | Unit-tested |
| Reaction, business, boost and paid media update parsing | Unit-tested |
| Payments: invoices, invoice links, shipping and pre-checkout answers | Mock-tested |
| Telegram Stars refunds and star transaction history | Mock-tested |
| Games: send game, set scores, high score tables | Mock-tested |
| Stories: post, edit, repost and delete with areas and uploads | Mock-tested |
| Forum topics and general topic management | Mock-tested |
| Invoice, payment, game and forum service message parsing | Unit-tested |
| In-process mock transport for testing bots without Telegram | Unit-tested |
| Live Telegram verification | 1.0 and 1.1.0 album upload live-tested, 1.2.0 pending |

## Requirements

- The Goose compiler. GooseGram is developed with Goose v2026.6 on
  Linux x86-64.
- OpenSSL (`libssl`) for the HTTPS transport, linked through the
  `ssl` extern block in `transport/http.goose:7`.
- A Telegram bot token from BotFather for live use. Tests and the
  mock transport need no token and no network.
- Optional: an HTTP proxy through the `https_proxy` or `HTTPS_PROXY`
  environment variable for TLS connections.

## Install

Import the package from this repository with a pinned revision, the
same way goose-wa imports its signal package, or by relative path
from a local checkout, the same way the programs in `examples/` do.
Either way every call uses the `goosegram::` prefix.

Keep the bot token out of source code. The client reads it from the
`BOT_TOKEN` environment variable (`client/client.goose:33`), or from
a named variable with `bot_from_env_named`
(`client/client.goose:37`).

## Quickstart

1. Create a bot with BotFather and put its token in the `BOT_TOKEN`
   environment variable.
2. Run `goose run examples/basic.goose`. It prints the library name
   and version, then calls `getMe` (`client/bot.goose:3`) and prints
   the bot username, group and inline capabilities. Without a token
   it prints the version and stops, which is the fastest smoke test.
3. Run `goose run examples/polling.goose`. It long-polls
   `getUpdates` through `poll_updates` (`client/updates.goose:42`),
   prints every update, answers `/start`, `/ping` and `/echo`, and
   acknowledges callback queries. Pass a round count after `--` to
   stop after that many poll rounds instead of running forever.
4. Message your bot from Telegram. Command parsing is
   `message_command` (`types/message.goose:314`): it strips the
   leading slash and any `@BotName` suffix, lowercases the command,
   and returns the remaining text as arguments.
5. Try `examples/keyboard.goose -- <chat-id>` to send an inline
   keyboard, then watch the callback arrive in the polling example.
   `examples/message.goose`, `examples/media.goose`,
   `examples/album.goose`, `examples/inline.goose`,
   `examples/group.goose` and `examples/file.goose` cover sending
   text, sending media by file or file id, uploading an album,
   answering an inline query, inspecting a chat, and downloading a
   file by file id.
6. For production, prefer a webhook: `examples/webhook.goose` shows
   info, set and delete. Set `WEBHOOK_SECRET` so Telegram sends the
   secret header, and compare it with `webhook_secret_matches`
   (`client/updates.goose:153`) before parsing the body with
   `parse_webhook_update` (`client/updates.goose:149`).

Every API call returns the result plus a `TgError`. Check it with
`error_is_none` (`errors.goose:42`) and print it with
`error_describe` (`errors.goose:101`). The examples all follow this
pattern.

## Concepts

### Client and options

`Bot` (`client/client.goose:6`) holds the token, options, polling
offset, last error and the cached `getMe` user. `new_bot`
(`client/client.goose:15`) uses default options;
`new_bot_with_options` (`client/client.goose:19`) takes a
`BotOptions` (`config.goose:20`): host, port, TLS on or off, request
timeout in milliseconds, maximum retries, retry base delay, maximum
retry wait, long-poll timeout in seconds, mock transport switch and
log level. Defaults are `api.telegram.org:443` over TLS, 30 second
timeout, 3 retries, 500 millisecond base delay, 60 second maximum
retry wait and a 30 second poll. `options_normalize`
(`config.goose:45`) clamps out-of-range values instead of failing,
so a partial options struct is safe to pass. `local_options`
(`config.goose:90`) points the client at a plain-HTTP local server
for tests, and `mock_options` (`config.goose:98`) enables the
in-process mock transport.

Token validation is structural only: non-empty, at most 128 bytes and
containing a colon. Whether Telegram accepts it is decided by the
first API call, usually `getMe`. `bot_masked_token`
(`client/client.goose:84`) returns a log-safe masked form.

### Errors and retry

Every failure is a `TgError` (`errors.goose:18`) with a kind, the
Telegram error code, the description, `retry_after` seconds for 429
responses and `migrate_to_chat_id` for group-to-supergroup migration.
Kinds cover invalid argument, unauthorized, forbidden, not found,
conflict, rate limited, server, transport, timeout, protocol and
unknown; `error_kind_from_code` (`errors.goose:50`) maps HTTP codes
to kinds. The response envelope parser is `parse_envelope`
(`api/json_util.goose:274`).

Calls retry automatically when the error is retryable
(`error_is_retryable`, `errors.goose:62`): rate limited, server,
transport and timeout failures retry with exponential backoff, and a
429 waits at least `retry_after` seconds, capped by the configured
maximum wait. The wait calculation is `retry_wait_ms`
(`errors.goose:127`) and the retry loop is `call_with_retry`
(`client/call.goose:43`). Permanent errors such as 401, 403 and 404
return immediately. Set `max_retries` to 0 to disable retrying and
handle 429 yourself.

### Chat ids

`ChatId` (`types/input.goose:5`) is either a numeric id built with
`chat_id` (`types/input.goose:10`) or a public username built with
`chat_username` (`types/input.goose:14`), with or without the leading
`@`. Every send and administration function takes a `ChatId`, so
private chats, groups, supergroups and channels share one code path.

### Updates, polling and webhooks

`Update` (`types/update.goose:87`) carries the update id, a kind, and
a typed payload for every Bot API update family: messages, edited
messages, channel posts, business connection, business messages,
deleted business messages, message reactions and reaction counts,
callback and inline queries, chosen inline results, shipping and
pre-checkout queries, purchased paid media, polls and poll answers,
chat member changes, join requests, and chat boosts added or
removed. `update_kind_from_name` (`types/update.goose:167`) maps
allowed-updates names to kinds, and `update_effective_message`
(`types/update.goose:212`) returns whichever message variant an
update carries, business messages included. Business messages also
fill the plain message fields, so older handlers keep working.

`poll_updates` keeps the offset in the bot: it requests updates from
the stored offset, then advances past the highest update id seen, so
a simple loop never reprocesses an update. `get_updates`
(`client/updates.goose:5`) exposes explicit offset, limit, timeout
and allowed-updates control, and `confirm_updates`
(`client/updates.goose:66`) advances the offset manually.
`poll_updates_allowed` (`client/updates.goose:53`) restricts the
update kinds Telegram sends, which is worth doing for busy bots.

A webhook and long polling are mutually exclusive on Telegram's side:
setting a webhook stops `getUpdates`, and deleting it resumes
polling. `set_webhook` (`client/updates.goose:75`) supports a
self-signed certificate upload, maximum connections, allowed updates,
dropping pending updates and the secret token.

### Messages and media

`Message` (`types/message.goose:148`) is a fixed-size struct covering
text, caption, entities, photos, audio, document, video, animation,
voice, video note, sticker, contact, location, venue, poll, dice,
invoice, successful and refunded payment and game payloads, forum
topic service events with `is_topic_message` and
`message_thread_id`, service events such as joins and title changes,
the pinned message id, business connection fields and whether an
inline keyboard is attached. A replied-to message is parsed into
`reply_chain`, up to `MAX_REPLY_DEPTH` (4) nested `ReplyMessage`
levels (`types/message.goose:90`) with sender, chat, text, caption
and media; `reply_truncated` marks a deeper chain and
`message_reply` (`types/message.goose:287`) returns the first level.
`message_kind` (`types/message.goose:236`) classifies the message
itself, including the game and invoice kinds.

Sending text takes `SendOptions` (`types/input.goose:39`): parse
mode, link preview switch, silent delivery, content protection,
reply target and reply markup JSON. `send_options_html`
(`types/input.goose:50`) and `send_options_markdown`
(`types/input.goose:56`) are the common presets, and
`options_with_markup` (`types/input.goose:62`) attaches a keyboard.

Each media kind has three send forms: by file id or URL
(`send_photo`, `client/media.goose:59`), by uploaded bytes with a
filename (`send_photo_upload`, `client/media.goose:66`), and by local
file path (`send_photo_file`, `client/media.goose:74`). The same
pattern covers video, animation, audio, voice, document, sticker and
video note. `MediaOptions` (`types/input.goose:69`) carries caption,
caption parse mode, duration, dimensions, performer, title, thumbnail
file id, spoiler, silent delivery and reply markup. Sticker sends
also accept the emoji field. `send_media_group`
(`client/media_group.goose:238`) sends 2 to 10 items as one album,
built with the `input_photo`, `input_video`, `input_audio` and
`input_document` constructors (`types/input.goose:235`) for file ids
and URLs, or the matching `_file` constructors for fresh uploads
read from disk and sent as `attach://` multipart parts. Photo and
video can mix in one album; audio only groups with audio and
documents only with documents, and the client rejects other mixes
before sending. In-memory bytes go through the `MediaGroupUploads`
builder (`types/input.goose:169`) and `send_media_group_uploads`
(`client/media_group.goose:246`), and thumbnails can be uploaded
the same way. `edit_message_media`
(`client/media_group.goose:261`) also accepts a local file path.

### Keyboards and callbacks

Inline keyboards are built row by row: `inline_keyboard_new`
(`types/keyboard.goose:73`), button constructors for callback, URL,
web app, switch-inline, switch-inline-current and pay buttons
(`types/keyboard.goose:27`), then `inline_keyboard_add_row`
(`types/keyboard.goose:77`) and `inline_keyboard_json`
(`types/keyboard.goose:134`) for the markup string. Rows hold at
most 8 buttons and keyboards at most 32 rows. Reply keyboards follow
the same shape with text, contact, location and web app buttons,
plus resize, one-time, persistent, selective and placeholder options
(`types/keyboard.goose:193`). `reply_keyboard_remove_json`
(`types/keyboard.goose:280`) and `force_reply_json`
(`types/keyboard.goose:294`) produce the other two markup forms.

Callback queries arrive inside updates; answer them with
`answer_callback_query` (`client/interaction.goose:10`) or the text
and alert shortcuts next to it, so the user's client stops showing a
loading indicator. Inline queries are answered through
`answer_inline_query` (`client/interaction.goose:46`) with results
built by the constructors in `types/inline_result.goose`:
`inline_article` (`types/inline_result.goose:72`), photo, gif, mpeg4
gif, video, audio, voice, document, location, venue, contact and
game results, plus cached variants such as `inline_cached_photo`
(`types/inline_result.goose:193`) and `inline_sticker` for file ids
already on Telegram. Captions, reply markup and text, location,
venue or contact input message content attach through the
`inline_result_with_*` helpers, and the answer call validates
required fields, unique ids and the 50 result limit first
(`inline_result_is_valid`, `types/inline_result.goose:304`).

### Payments

An invoice is a title, description, payload, currency and a list of
`LabeledPrice` values (`types/payment.goose:3`, built with
`labeled_price` at `types/payment.goose:8`); `invoice_total`
(`types/payment.goose:27`) sums the prices. `send_invoice`
(`client/payment.goose:117`) sends one to a chat, and
`create_invoice_link` (`client/payment.goose:159`) returns a
shareable link instead. `InvoiceOptions` (`client/payment.goose:3`)
carries the provider token, tips, subscription period, provider
data, invoice photo, which buyer details to request, flexible
shipping, and for `send_invoice` the message thread, notification,
content protection and reply fields. Telegram Stars invoices use
currency `XTR` with an empty provider token and exactly one price;
the client rejects anything else before sending. A subscription
link needs `XTR` and the 2592000 second period, also checked up
front.

When the invoice asks for a shipping address, a shipping query
arrives in an update; answer it with `answer_shipping_query_ok`
(`client/payment.goose:245`) and `ShippingOption` values
(`types/payment.goose:35`, built with `shipping_option` at
`types/payment.goose:42`), or `answer_shipping_query_error`
(`client/payment.goose:252`). The pre-checkout query that follows
is answered with `answer_pre_checkout_query_ok`
(`client/payment.goose:287`) or `answer_pre_checkout_query_error`
(`client/payment.goose:294`), and the paid message then carries
`successful_payment` with its order info. Star payments can be
refunded with `refund_star_payment` (`client/payment.goose:302`),
and `get_star_transactions` (`client/payment.goose:325`) pages
through the bot's Star history as `StarTransaction` values
(`types/payment.goose:117`) whose source and receiver are
`TransactionPartner` values (`types/payment.goose:103`): a user, a
chat, or one of Telegram's own partners, with the invoice payload
and subscription period kept when present.

### Games

`send_game` (`client/game.goose:8`) sends a game registered with
BotFather by its short name, taking the usual `SendOptions`. The
game message parses into `Game` (`types/game.goose:3`) with title,
description, photo sizes, text and animation. When the player taps
play, a callback query arrives with `game_short_name` set instead
of data; `callback_is_game` (`types/game.goose:19`) tells the two
apart. Scores are written with `set_game_score`
(`client/game.goose:43`) for a chat message, which returns the
edited message, or an empty message when Telegram answers plain
true because the score did not change the message, and with
`set_inline_game_score` (`client/game.goose:85`) for an inline
message. `get_game_high_scores` (`client/game.goose:109`) and
`get_inline_game_high_scores` (`client/game.goose:149`) read the
table back as `GameHighScore` values (`types/game.goose:13`).
`GameScoreOptions` (`client/game.goose:3`) carries the force and
disable-edit-message switches.

### Stories

Stories are posted on behalf of a business account through its
business connection: `post_story` (`client/story.goose:173`) takes
the connection id, an `InputStoryContent`
(`types/story.goose:8`) and an active period of 21600, 43200,
86400 or 172800 seconds, validated before sending with
`story_active_period_is_valid` (`types/story.goose:270`). Content
is a photo or video by file id or URL (`input_story_photo`,
`types/story.goose:26`; `input_story_video`,
`types/story.goose:33`), by local file path
(`input_story_photo_file`, `types/story.goose:42`;
`input_story_video_file`, `types/story.goose:59`), or as uploaded
bytes through `post_story_upload` (`client/story.goose:193`) with
`input_story_photo_upload` (`types/story.goose:67`) or
`input_story_video_upload` (`types/story.goose:79`); uploads go
out as multipart with an `attach://` reference. `StoryOptions`
(`types/story.goose:262`) carries the caption, its parse mode and
entities, posting to the chat page, and content protection.
Clickable areas are built with `story_area_location`
(`types/story.goose:149`), `story_area_reaction`
(`types/story.goose:163`), `story_area_link`
(`types/story.goose:175`) and `story_area_unique_gift`
(`types/story.goose:187`) as `StoryArea` values
(`types/story.goose:127`). `edit_story` (`client/story.goose:250`)
and `edit_story_upload` (`client/story.goose:270`) replace a
posted story, `repost_story` (`client/story.goose:218`) reposts
another chat's story, and `delete_story`
(`client/story.goose:293`) removes one. Every call returns the
`Story` (`types/story.goose:3`): the chat it belongs to and its
id.

### Forum topics

In a forum supergroup, `create_forum_topic`
(`client/forum.goose:16`) creates a topic and returns the
`ForumTopic` (`types/forum.goose:3`) with its
`message_thread_id`, name and icon; `ForumTopicOptions`
(`types/forum.goose:25`, built with `forum_topic_options` at
`types/forum.goose:32`) carries the icon color and custom emoji
icon. `edit_forum_topic` (`client/forum.goose:49`) renames a topic
or changes its icon, with `clear_icon_custom_emoji_id` sending the
empty string Telegram expects to remove the icon. Topics close,
reopen, delete and unpin through `close_forum_topic`
(`client/forum.goose:81`), `reopen_forum_topic`
(`client/forum.goose:87`), `delete_forum_topic`
(`client/forum.goose:93`) and `unpin_all_forum_topic_messages`
(`client/forum.goose:99`). The general topic has its own calls:
`edit_general_forum_topic` (`client/forum.goose:106`),
`close_general_forum_topic` (`client/forum.goose:125`),
`reopen_general_forum_topic` (`client/forum.goose:131`),
`hide_general_forum_topic` (`client/forum.goose:137`),
`unhide_general_forum_topic` (`client/forum.goose:143`) and
`unpin_all_general_forum_topic_messages`
(`client/forum.goose:149`). Sending into a topic is the
`message_thread_id` send option, and topic service messages parse
into `forum_topic_created`, `forum_topic_edited`,
`forum_topic_closed`, `forum_topic_reopened` and the general topic
hidden and unhidden flags on the message.

### Mock transport

Setting `use_mock` in the options, or using `mock_options`, routes
every API call to an in-process queue instead of the network. Queue
responses with `mock_push_ok` (`api/mock.goose:42`) and
`mock_push_error` (`api/mock.goose:50`), run the bot logic, then
inspect what it sent through `mock_request_count`,
`mock_last_request_path` and `mock_last_request_body`
(`api/mock.goose:80`). This is how the client tests run, and it works
for testing your own bot handlers without a token.

### Fixed-size types

Goose structs with growable fields can only live in restricted
places, so GooseGram types use fixed-size string fields: message text
up to 4096 bytes, captions 1024, file ids 256, markup 8192, and so
on. Parsing truncates longer values on a UTF-8 boundary through
`trunc_str` (`api/json_util.goose:6`) instead of failing. Telegram's
own limits are close to these sizes, so truncation is rare in
practice, but a very long description or bio can be cut.

## API reference

### Client and configuration

- `new_bot`, `new_bot_with_options`, `bot_from_env`,
  `bot_from_env_named`, `bot_is_valid`, `bot_error`,
  `bot_clear_error`, `bot_masked_token` in `client/client.goose`.
- `default_options`, `options_normalize`, `options_is_valid`,
  `local_options`, `mock_options`, `library_name`,
  `library_version` in `config.goose`.
- `no_error`, `tg_error`, `error_is_none`, `error_is_kind`,
  `error_is_retryable`, `error_kind_name`, `error_describe`,
  `retry_wait_ms` in `errors.goose`.
- `set_log_level`, `current_log_level`, `log_debug`, `log_info`,
  `log_warn`, `log_error`, `log_tg_error` in `logger.goose`. Logging
  is off by default and writes to standard output with a `goosegram`
  prefix.

### Bot identity and settings

- `get_me` (`client/bot.goose:3`), `log_out`
  (`client/bot.goose:18`), `close_bot` (`client/bot.goose:24`).
- `set_my_commands` (`client/bot.goose:30`), `delete_my_commands`,
  `get_my_commands`, with scope builders `command_scope_default`
  (`client/bot.goose:81`) through `command_scope_chat_member`.
- `set_my_name`, `get_my_name`, `set_my_description`,
  `get_my_description`, `set_my_short_description`,
  `get_my_short_description` in `client/bot.goose`.
- `set_chat_menu_button`, `get_chat_menu_button` with raw JSON menu
  buttons, and `set_my_default_administrator_rights`.

### Updates and webhooks

- `get_updates` (`client/updates.goose:5`), `poll_updates`
  (`client/updates.goose:42`), `poll_updates_allowed`,
  `confirm_updates`.
- `set_webhook` (`client/updates.goose:75`), `set_webhook_url`,
  `delete_webhook`, `get_webhook_info`.
- `parse_webhook_update` and `webhook_secret_matches` for the
  receiving side.

### Messages

- `send_message` (`client/message.goose:5`), `send_message_html`,
  `send_message_markdown`, `reply_message`.
- `forward_message`, `forward_messages`, `copy_message`,
  `copy_messages`.
- `edit_message_text`, `edit_inline_message_text`,
  `edit_message_caption`, `edit_message_reply_markup`.
- `delete_message`, `delete_messages`, `pin_chat_message`,
  `unpin_chat_message`, `unpin_all_chat_messages`.
- `send_chat_action` (`client/message.goose:263`), `send_dice`,
  `send_location`, `send_venue`, `send_contact`, `send_poll`,
  `stop_poll`, `set_message_reaction`.

### Media

- `send_photo`, `send_video`, `send_animation`, `send_audio`,
  `send_voice`, `send_document`, `send_sticker`, `send_video_note`,
  each with `_upload` and `_file` variants, in `client/media.goose`.
- `send_media_group` (`client/media_group.goose:238`),
  `send_media_group_uploads` (`client/media_group.goose:246`),
  `send_media_group_files` and `edit_message_media`
  (`client/media_group.goose:261`) in `client/media_group.goose`,
  with `InputMedia`, `InputMediaUpload` and the
  `MediaGroupUploads` builder in `types/input.goose`.
- `get_user_profile_photos` (`client/media.goose:268`) returns the
  total count and a flattened list of photo sizes.
- `photo_largest` (`types/media.goose:102`) picks the biggest size
  from a photo array, and `mime_from_filename`
  (`types/media.goose:116`) maps common extensions for uploads.

### Chats and administration

- `get_chat` (`client/chat.goose:6`), `get_chat_member_count`,
  `get_chat_member`, `get_chat_administrators`, `leave_chat`.
- `ban_chat_member`, `unban_chat_member`, `restrict_chat_member`,
  `promote_chat_member`, `set_chat_administrator_custom_title`,
  `ban_chat_sender_chat`, `unban_chat_sender_chat`,
  `set_chat_permissions`, with `permissions_json` and
  `all_permissions` (`client/chat.goose:98`).
- `export_chat_invite_link`, `create_chat_invite_link`,
  `edit_chat_invite_link`, `revoke_chat_invite_link`,
  `approve_chat_join_request`, `decline_chat_join_request`.
- `set_chat_title`, `set_chat_description`, `set_chat_photo`,
  `set_chat_photo_file`, `delete_chat_photo`,
  `set_chat_sticker_set`, `delete_chat_sticker_set`.

### Interaction and files

- `answer_callback_query` (`client/interaction.goose:10`),
  `answer_callback_text`, `answer_callback_alert`,
  `answer_inline_query` (`client/interaction.goose:46`) and
  `answer_web_app_query` in `client/interaction.goose`.
- `InlineQueryResult` (`types/inline_result.goose:5`) with
  constructors for article, photo, gif, mpeg4 gif, video, audio,
  voice, document, location, venue, contact, game, sticker and the
  cached variants, plus `inline_result_with_caption`,
  `inline_result_with_markup`, `inline_result_with_text`,
  `inline_result_with_content` and the location, venue and contact
  content builders in `types/inline_result.goose`.
- `get_file` (`client/file.goose:6`), `download_file`,
  `download_file_to`, `download_file_path`, `file_download_url`.

### Payments

- `send_invoice` (`client/payment.goose:117`),
  `create_invoice_link` (`client/payment.goose:159`) and
  `InvoiceOptions` (`client/payment.goose:3`) with
  `invoice_options_with_tips` in `client/payment.goose`.
- `answer_shipping_query`, `answer_shipping_query_ok`
  (`client/payment.goose:245`), `answer_shipping_query_error`
  (`client/payment.goose:252`), `answer_pre_checkout_query`,
  `answer_pre_checkout_query_ok` (`client/payment.goose:287`) and
  `answer_pre_checkout_query_error` (`client/payment.goose:294`).
- `refund_star_payment` (`client/payment.goose:302`) and
  `get_star_transactions` (`client/payment.goose:325`).
- `LabeledPrice`, `ShippingOption`, `Invoice`,
  `SuccessfulPayment`, `RefundedPayment`, `TransactionPartner` and
  `StarTransaction` in `types/payment.goose`, with `labeled_price`,
  `labeled_prices_json`, `invoice_total`, `shipping_option` and
  `shipping_options_json`.

### Games

- `send_game` (`client/game.goose:8`), `set_game_score`
  (`client/game.goose:43`), `set_inline_game_score`
  (`client/game.goose:85`), `get_game_high_scores`
  (`client/game.goose:109`), `get_inline_game_high_scores`
  (`client/game.goose:149`) and `GameScoreOptions`
  (`client/game.goose:3`) in `client/game.goose`.
- `Game`, `GameHighScore` and `callback_is_game`
  (`types/game.goose:19`) in `types/game.goose`.

### Stories

- `post_story` (`client/story.goose:173`), `post_story_upload`
  (`client/story.goose:193`), `repost_story`
  (`client/story.goose:218`), `edit_story`
  (`client/story.goose:250`), `edit_story_upload`
  (`client/story.goose:270`) and `delete_story`
  (`client/story.goose:293`) in `client/story.goose`.
- `Story`, `InputStoryContent`, `InputStoryUpload`, `StoryArea`
  and `StoryOptions` in `types/story.goose`, with the
  `input_story_*` content constructors, the `story_area_*` area
  constructors, `story_content_json`, `story_area_json`,
  `story_areas_json` and `story_active_period_is_valid`.

### Forum topics

- `create_forum_topic` (`client/forum.goose:16`),
  `edit_forum_topic` (`client/forum.goose:49`),
  `close_forum_topic`, `reopen_forum_topic`, `delete_forum_topic`
  and `unpin_all_forum_topic_messages` in `client/forum.goose`.
- `edit_general_forum_topic` (`client/forum.goose:106`),
  `close_general_forum_topic`, `reopen_general_forum_topic`,
  `hide_general_forum_topic`, `unhide_general_forum_topic` and
  `unpin_all_general_forum_topic_messages`.
- `ForumTopic`, `ForumTopicCreated`, `ForumTopicEdited`,
  `ForumTopicOptions` and `forum_topic_options` in
  `types/forum.goose`.

### Types and parsing

- `User` with `user_display_name` and `user_mention` in
  `types/user.goose`.
- `Chat`, `ChatMember`, `ChatPermissions`, `ChatInviteLink`,
  `ChatAdministratorRights` in `types/chat.goose`.
- `PhotoSize`, `Audio`, `Document`, `Video`, `Animation`, `Voice`,
  `VideoNote`, `Sticker`, `TgFile` in `types/media.goose`.
- `Message`, `ReplyMessage`, `MessageEntity`, `Contact`,
  `Location`, `Venue`, `Poll`, `PollOption`, `Dice` in
  `types/message.goose`.
- `Update`, `CallbackQuery`, `InlineQuery`, `ChosenInlineResult`,
  `ChatMemberUpdated`, `ChatJoinRequest`, `PollAnswer` in
  `types/update.goose`; `ReactionType`, `MessageReactionUpdated`
  and `MessageReactionCountUpdated` in `types/reaction.goose`;
  `BusinessConnection`, `BusinessBotRights` and
  `BusinessMessagesDeleted` in `types/business.goose`;
  `ChatBoost`, `ChatBoostUpdated` and `ChatBoostRemoved` in
  `types/boost.goose`; `PaidMediaPurchased`, `ShippingQuery` and
  `PreCheckoutQuery` in `types/paid_media.goose`.
- Parsers for every type above in `api/parse.goose`,
  `api/parse_update.goose` and `api/parse_stage2.goose`, including
  `parse_message` (`api/parse.goose:748`), `parse_update`
  (`api/parse.goose:756`) and `parse_updates`
  (`api/parse.goose:764`) for webhook bodies and stored JSON, plus
  `parse_invoice` (`api/parse_stage2.goose:200`), `parse_game`
  (`api/parse_stage2.goose:208`), `parse_story`
  (`api/parse_stage2.goose:216`) and `parse_forum_topic`
  (`api/parse_stage2.goose:224`).

## Project structure

```text
goosegram/
  goosegram.goose        package entry, imports every module
  config.goose           BotOptions, defaults, normalization
  errors.goose           TgError, kinds, retry wait calculation
  logger.goose           leveled logger, off by default
  types/
    user.goose           User, display name, mention
    chat.goose           Chat, ChatMember, permissions, invite links
    media.goose          photo, audio, video, sticker, file types
    message.goose        Message, reply chain, entities, poll
    reaction.goose       reaction types and reaction updates
    business.goose       business connection and rights
    boost.goose          chat boost source, added and removed
    paid_media.goose     paid media purchase, shipping, checkout
    payment.goose        prices, invoice, payment, star transactions
    game.goose           game, high scores, game callback check
    story.goose          story content, areas, options
    forum.goose          forum topic and topic options
    update.goose         Update, callback, inline, member updates
    inline_result.goose  inline query result shapes and builders
    keyboard.goose       inline and reply keyboard builders
    input.goose          ChatId, send and media options, commands
  api/
    json_util.goose      JSON parameter builder, envelope parser
    parse.goose          typed JSON parsers for API objects
    parse_update.goose   reaction, business, boost, update parsers
    parse_stage2.goose   payment, game, story, forum parsers
    mock.goose           in-process mock transport and recorder
  transport/
    http.goose           HTTPS client over OpenSSL, proxy, redirects
  client/
    client.goose         Bot struct, construction, token handling
    call.goose           call pipeline, retry loop, multipart builder
    bot.goose            getMe, commands, name, menu button
    updates.goose        long polling and webhooks
    message.goose        send, edit, delete, forward, pin, poll
    media.goose          media sends and profile photos
    media_group.goose    albums, attach uploads, media editing
    chat.goose           chat info and administration
    interaction.goose    callback, inline and web app answers
    payment.goose        invoices, checkout answers, stars
    game.goose           send game, scores, high scores
    story.goose          post, edit, repost, delete stories
    forum.goose          forum and general topic management
    file.goose           getFile and downloads
  examples/              one runnable program per topic
  test/                  unit, mock and HTTP mock tests
```

## Examples

| Example | Shows |
| --- | --- |
| `examples/basic.goose` | Version print and `getMe` |
| `examples/polling.goose` | Long polling loop, commands, callbacks |
| `examples/webhook.goose` | Webhook info, set and delete |
| `examples/message.goose` | Chat action and sending text |
| `examples/media.goose` | Sending media by file path or file id |
| `examples/album.goose` | Uploading an album of local files |
| `examples/inline.goose` | Answering an inline query |
| `examples/keyboard.goose` | Inline keyboard with callback and URL buttons |
| `examples/group.goose` | Chat info, member count, administrators |
| `examples/file.goose` | Downloading a file by file id |
| `examples/payment.goose` | Sending a Stars invoice and creating an invoice link |
| `examples/game.goose` | Sending a registered game by short name |
| `examples/story.goose` | Posting a photo story on a business connection |
| `examples/forum.goose` | Creating a forum topic and printing its thread id |

Examples read the token from `BOT_TOKEN` and take chat ids and other
input as arguments after `--`. They are checked with the compiler in
development but are not run against Telegram by the test suite.

## Tests

| Test | Covers |
| --- | --- |
| `test/config_test.goose` | Options defaults, normalization, validation |
| `test/errors_logger_test.goose` | Error kinds, 429 parsing, retry waits, logger |
| `test/types_test.goose` | Chat ids, options, commands, media helpers |
| `test/keyboard_test.goose` | Inline and reply keyboard JSON |
| `test/parse_test.goose` | User, chat, message, update and poll parsing |
| `test/mock_client_test.goose` | Full client flow against the mock transport |
| `test/retry_test.goose` | 429 and 502 retry, no-retry permanent errors |
| `test/http_mock_test.goose` | Real HTTP transport against a local mock server |
| `test/keepalive_test.goose` | Connection reuse, chunked body, reconnect after close |
| `test/stage1_test.goose` | Inline results, album uploads, reply chain, new updates |
| `test/stage2_test.goose` | Payments, games, stories, forum topics, service parsing |

Run each test with `goose run test/<name>_test.goose` from the project
root; a silent exit with status 0 is a pass. The HTTP mock test needs
its server: start `goose test/mock_server.goose -- 18741`, then run the
test with `MOCK_PORT=18741` in the environment. It verifies the plain
HTTP transport, multipart upload encoding, file download bytes and
Telegram-style error envelopes end to end, locally.

## Protocol notes

- Bot API calls are HTTPS POSTs to
  `https://api.telegram.org/bot<token>/<method>` with a JSON body,
  or multipart form data for uploads. Responses use the standard
  envelope with `ok`, `result`, `error_code`, `description` and
  `parameters`.
- The transport (`transport/http.goose`) is a small HTTP/1.1 client
  over OpenSSL BIO with SNI and certificate verification, socket
  timeouts, chunked and content-length bodies, GET redirects for file
  downloads, and HTTP proxy CONNECT support from the environment.
- Sequential calls to the same host reuse one keep-alive connection
  (`http_pool_acquire`, `transport/http.goose:116`), so long polling
  and the reply that follows it share a single TLS handshake. A
  pooled connection that the server closed while idle is detected
  before anything is written and replaced transparently; a request
  that was already written but got no complete response is never
  retried automatically, so a send cannot be duplicated by the
  reconnect logic.
- Long polling holds the request open for the poll timeout; the
  client extends the socket timeout past the poll window so a quiet
  period returns an empty list instead of a transport error.
- File downloads go through `getFile` first, then the file path URL.
  The Bot API limits bot downloads to 20 MB, and
  `download_file_path` (`client/file.goose:21`) enforces that cap
  while reading.
- Uploads are read fully into memory before sending. Telegram allows
  up to 50 MB for bot uploads, so very large files need care on
  small machines.

## Limitations

- The 1.2.0 payments, games, stories and forum topics additions
  are mock and unit-tested; they still want a live pass against
  Telegram.
- Bot API only: no MTProto, no user accounts, no reading chats the
  bot is not in.
- Sticker set management is not implemented yet. Business, boost,
  reaction and paid media updates parse into typed payloads, but
  there are no send-side helpers for those families yet.
- Stories need a business connection whose rights include managing
  stories, games need a game registered with BotFather under the
  short name being sent, and forum topic calls need a forum
  supergroup where the bot may manage topics.
- Reply chains keep the largest photo size per level instead of
  every size, and stop at 4 levels. Profile photos are flattened
  across size sets.
- Menu buttons are raw JSON in both directions.
- Calls are blocking and the mock queue is a single global queue, so
  one process should drive one bot at a time, or serialize calls.
- Socket timeout constants target Linux; other platforms are
  untested.

## Security notes

- Keep the token in the environment, never in source or logs.
  `bot_masked_token` exists for the rare log line that needs to
  identify which bot is running.
- The file download URL contains the token. Treat
  `file_download_url` output as a secret and prefer
  `download_file_to`, which never exposes it.
- Always set a webhook secret and compare the
  `X-Telegram-Bot-Api-Secret-Token` header with
  `webhook_secret_matches` before trusting a webhook body.
- Error descriptions come from Telegram and are safe to log, but
  request bodies can contain user text; the logger never prints
  bodies.

## Development

- Format with `goose format .` and verify with
  `goose format --check .`.
- Type-check everything with `goose check goosegram.goose`, then each
  file in `examples/` and `test/`. The bar is zero warnings.
- Run the tests listed above, including the HTTP mock pair.
- New code goes in a new file per topic, under 1000 lines, without
  code comments, matching the goose-wa conventions. Update this
  README's line references and `CHANGELOG.md` with every change.
