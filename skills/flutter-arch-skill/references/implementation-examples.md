# Implementation examples

These examples use an inbox and message thread to show how the layers fit together. Adapt the illustrative file names, API fields, and feature boundaries to the code in the target app. [Package inventory](tooling.md#package-inventory)

## Feature and workspace ownership

| Example location | Responsibility |
| --- | --- |
| `lib/features/inbox/` | Owns the conversation list, filters, and actions for starting a conversation. |
| `lib/features/message_thread/` | Owns the thread screen, send and retry actions, attachments, and reactions. |
| `lib/shared/features/messaging/` | Owns domain types, JSON models, mappers, and cache contracts shared by the inbox and thread. |
| `lib/shared/features/account/` | Owns the session and reusable user profiles. |
| `lib/app/navigation/inbox_workspace.dart` | Coordinates the inbox and selected thread. It forwards thread updates to the list preview when needed. |

## Message history from Page to HTTP

| Step | Example implementation |
| --- | --- |
| Entry and presentation | `InboxWorkspace` opens the selected thread. `MessageThreadPage` renders `MessageThreadCubit` state and forwards actions such as loading older messages. The signed-in workspace owns the Cubit and supplies the selected thread ID. |
| Use case | `LoadMessageHistoryUseCase` takes the thread ID and an optional `before` or `after` cursor. It delegates to `MessageRepository.loadHistory` and returns `PageResult<Message>`. |
| Repository | `MessageRepositoryImpl` receives the abstract `MessageRemoteDataSource` and is registered with `@LazySingleton(as: MessageRepository)`. It applies the existing request error wrapper and uses a pagination helper to map items to domain entities. |
| Data source | `MessageRemoteDataSource` and `MessageRemoteDataSourceImpl` share `message_remote_data_source.dart`. Register the implementation by contract. It uses configured Dio to call an endpoint such as `GET /threads/{id}/messages`. A request can send `before` for older items or `after` to fill a gap. Include cursor parameters when supplied. |
| Mapping | `MessageModel.fromJson` reads the response fields and the data-layer mapper's `toEntity()` converts the DTO to the Freezed `Message` entity. The pagination helper carries the returned items, the next cursor, and whether more items are available. |

Reuse message mapping across REST, cache records, and real-time events when they share the same schema. Keep conversions in the data layer. If the API encodes sequence numbers as decimal strings, decode them as `BigInt` to preserve their range in the domain.

Check paths, fields, and pagination semantics against the target project's API contract.

## Message history widget

In `lib/features/message_thread/presentation/widgets/message_history_error_widget.dart`, render the failure message and provide a retry action.

```dart
import 'package:flutter/material.dart';

class MessageHistoryErrorWidget extends StatelessWidget {
  const MessageHistoryErrorWidget({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        TextButton(onPressed: onRetry, child: Text(retryLabel)),
      ],
    );
  }
}
```

In `presentation/pages/message_thread_page.dart`, return the widget from the error branch of the page's `BlocBuilder`. Pass the display message and localized retry label, then wire the callback to the Cubit provided by the workspace.

```dart
return MessageHistoryErrorWidget(
  message: errorMessage,
  retryLabel: retryLabel,
  onRetry: context.read<MessageThreadCubit>().retryHistory,
);
```

## Cache-first inbox

1. `InboxWorkspace` creates a factory-scoped `InboxCubit` with `BlocProvider(create: ...)` and starts it with the signed-in account ID. `InboxPage` renders its state.
2. On the first refresh, the Cubit reads the account's list from the `InboxCache` domain contract and displays cached conversations and previews while the network request runs.
3. `LoadInboxUseCase` delegates to `InboxRepository`. Its implementation reads a page through the injected data source and maps DTOs to `PageResult<Conversation>`. Use the offset or cursor style supported by the target endpoint.
4. The Cubit merges appended pages by conversation ID, saves the result through the cache contract, and reports network errors without clearing the visible list.

## App wiring and real-time updates

- Initialize DI in the app entry point, restore the session, and let AutoRoute guards open the signed-in workspace when the session is valid. Keep Cubit creation and disposal with the route or workspace that owns it.
- Configure Dio, preferences, and platform-specific SQLite factories in an Injectable module. A single SQLite implementation can serve several domain cache interfaces. Include both the API environment and user identity in the cache scope when one app can connect to multiple servers. For web SQLite, ship the worker and WASM assets required by the configured database factory.
- Keep the authenticated WebSocket in a shared transport. A data source decodes frames into typed domain events. The Cubit merges those events by stable ID and fills gaps through HTTP after reconnect, using the last confirmed history cursor even if a newer event has already arrived.

## Writes and platform adapters

- For outgoing messages, the Cubit can show a pending message before confirmation. Keep the client-generated message ID and any already uploaded attachment IDs when retrying. Pass domain values through the send use case. When the repository builds a request DTO from an entity, use the data mapper's `toModel()` before serializing the DTO.
- For calls, an app-level host can show an incoming call over the current screen. A call use case coordinates server operations and events through a shared repository. The WebRTC adapter owns local media, peer connections, and release of those resources when a session ends.

## Verification examples

| Change | Example checks |
| --- | --- |
| Inbox interaction or paging | Open the inbox from its real entry point, show cached entries, load another page, and retry a failed refresh. |
| DTO or domain mapping | Decode representative REST, cached, and real-time payloads into the expected entities. |
| Optimistic sends and retries | Show a pending item, simulate a failure, and verify retry reuses the same ID. |
| Realtime or catch-up | Reconnect after a gap and verify missed messages appear once and in order. |
| Cache schema or account scope | Use `sqflite_common_ffi` to test reopening, migration, and account isolation. |
