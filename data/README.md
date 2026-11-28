# Data

The Room data layer implements 43 operations across six repositories: room
membership, proposals/votes, availability, collaboration, expenses/settlements,
notifications, Calendar links, and SSE.

## Room organization

The focused implementations are in `lib/src/repository/`, alongside the base implementation:

- `room_membership_repository_impl.dart`: rooms, members, and realtime.
- `room_proposal_repository_impl.dart`: proposals, voting, comments, itinerary.
- `room_availability_repository_impl.dart`: availability polls.
- `room_collaboration_repository_impl.dart`: plan, attendance, preferences, rides.
- `room_expense_repository_impl.dart`: expenses and settlements.
- `room_integration_repository_impl.dart`: notifications and Calendar links.

Their contracts are in `domain/lib/src/repository/`, alongside the base
`Repository`. Use cases and tests call the focused repositories directly.
Existing credential/mapping helpers are shared through `RoomRepositoryContext`.

Each of the 43 operations has a use case in
`domain/lib/src/usecase/letplay/<group>/`. Future operations use the base
Input/Output pattern; watching events returns `Stream<RoomEvent>`.
The original create-room import path re-exports its membership use case.

## Backend configuration

Pass `--dart-define=LETS_PLAY_API_BASE_URL=https://your-backend.example` when
launching the app. The default is `http://10.0.2.2:8082` for an Android emulator.
Use the backend origin without an `/api` suffix; service paths include it.
Room requests use a dedicated client, separate from the legacy sample endpoints.

## Credentials and realtime

- Account authentication uses the Let's Play session token saved through
  `AppPreferences.saveAccessToken`. Supabase tokens are not interchangeable.
- Guest tokens are stored per room in `FlutterSecureStorage`. Create/join await
  persistence before returning, and returned entities omit the credential so
  the base use-case logger cannot expose it.
- A room's saved guest membership takes precedence over the current account.
  Claim sends both the account session and the room's guest token.
- Guest tokens remain after leaving so historical personal expenses can still
  be retrieved where the backend permits it.
- Callers own guestId/requestId generation. Reuse requestId when retrying the
  same create operation.
- SSE reconnects after transient failures with the latest complete event ID.
  Cancellation closes the connection/timer; terminal 4xx errors close the
  stream. Keep-alives and unsupported event types are ignored.

## Code generation

Generate the grouped use cases first, from the `domain` package:

```powershell
dart run build_runner build --force-jit --build-filter="lib/src/usecase/letplay/**" --build-filter="lib/src/di/di.config.dart"
```

Then run from the `data` package:

```powershell
dart run build_runner build --force-jit --build-filter="lib/src/repository/source/api/model/letplay/**" --build-filter="lib/src/di/di.config.dart"
```

Generated files follow the repository's existing ignore rules.

## Verification

```powershell
flutter test --no-pub test/repository/room_repository_impl_test.dart test/repository/room_sse_test.dart
dart analyze lib test/repository/room_repository_impl_test.dart test/repository/room_sse_test.dart test/repository/room_test_support.dart
```

The tests use a fake Dio adapter and mocked storage; they do not contact a live
backend or open the device's secure storage.
