import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRoomRepositoryContext extends Mock implements RoomRepositoryContext {}

class _MockSocialMediaApiService extends Mock implements SocialMediaApiService {}

class _MockRoomApiClient extends Mock implements RoomApiClient {}

void main() {
  late _MockRoomRepositoryContext context;
  late _MockSocialMediaApiService service;
  late _MockRoomApiClient client;
  late MomentRepositoryImpl momentRepository;
  late SocialRepositoryImpl socialRepository;

  setUp(() {
    context = _MockRoomRepositoryContext();
    service = _MockSocialMediaApiService();
    client = _MockRoomApiClient();

    when(() => client.resolveMediaUrl(any())).thenAnswer(
      (invocation) => invocation.positionalArguments.first as String? ?? '',
    );
    when(() => context.unifiedToken()).thenAnswer((_) async => 'token-123');
    when(() => context.optionalUnifiedToken()).thenAnswer((_) async => 'token-123');
    when(() => context.optionalAccountToken()).thenAnswer((_) async => 'acc-token-123');

    final userMapper = ApiSocialUserDataMapper(client);
    final placementMapper = ApiMomentPlacementDataMapper();

    momentRepository = MomentRepositoryImpl(
      context,
      service,
      ApiAccountDataMapper(),
      ApiMediaAssetDataMapper(client),
      ApiMomentDataMapper(client, placementMapper),
      ApiMomentReceiptDataMapper(placementMapper),
      ApiPhotoPlacementDataMapper(client, userMapper),
      ApiPhotoCommentDataMapper(userMapper),
    );

    final requestMapper = ApiFriendRequestDataMapper();
    socialRepository = SocialRepositoryImpl(
      context,
      service,
      ApiFriendDataMapper(client),
      requestMapper,
      ApiFriendRequestsDataMapper(requestMapper),
      ApiBlockedUserDataMapper(),
      ApiConversationDataMapper(userMapper),
      ApiChatMessageDataMapper(),
      ApiUnreadSummaryDataMapper(),
    );
  });

  group('MomentRepositoryImpl', () {
    test('publishMoment forwards fields and maps receipt', () async {
      when(
        () => service.publishMoment(
          accessToken: any(named: 'accessToken'),
          clientMutationId: any(named: 'clientMutationId'),
          mediaAssetId: any(named: 'mediaAssetId'),
          caption: any(named: 'caption'),
          personalDestination: any(named: 'personalDestination'),
          roomId: any(named: 'roomId'),
        ),
      ).thenAnswer(
        (_) async => const ApiMomentReceiptData(
          momentId: 'mom-1',
          revision: 1,
          placements: [
            ApiMomentPlacementData(
              id: 'plc-1',
              kind: 'PERSONAL',
              status: 'ACTIVE',
            ),
          ],
        ),
      );

      final receipt = await momentRepository.publishMoment(
        clientMutationId: 'mut-1',
        mediaAssetId: 'med-1',
        caption: 'Chiều nắng',
        audienceMode: PersonalAudienceMode.owner,
      );

      expect(receipt.momentId, 'mom-1');
      expect(receipt.placements, hasLength(1));
      expect(receipt.placements.first.kind, PlacementKind.personal);
    });

    test('getPhotoFeed maps placements and reactions', () async {
      when(
        () => service.getPhotoFeed(
          accessToken: any(named: 'accessToken'),
        ),
      ).thenAnswer(
        (_) async => const [
          ApiPhotoPlacementData(
            placementId: 'plc-1',
            momentId: 'mom-1',
            kind: 'PERSONAL',
            url: 'https://example.com/1.png',
            caption: 'Cà phê sáng',
            reactionCount: 3,
            myReaction: 'HEART',
            author: ApiSocialUserData(id: 'u-1', displayName: 'Linh'),
          ),
        ],
      );

      final feed = await momentRepository.getPhotoFeed();

      expect(feed, hasLength(1));
      expect(feed.first.placementId, 'plc-1');
      expect(feed.first.myReaction, PhotoReaction.heart);
      expect(feed.first.author.displayName, 'Linh');
    });

    test('setPhotoReaction & removePhotoReaction call service cleanly', () async {
      when(
        () => service.setPhotoReaction(
          accessToken: any(named: 'accessToken'),
          placementId: any(named: 'placementId'),
          reactionType: any(named: 'reactionType'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => service.removePhotoReaction(
          accessToken: any(named: 'accessToken'),
          placementId: any(named: 'placementId'),
        ),
      ).thenAnswer((_) async {});

      await momentRepository.setPhotoReaction(
        placementId: 'plc-1',
        reaction: PhotoReaction.fire,
      );
      await momentRepository.removePhotoReaction(
        placementId: 'plc-1',
      );

      verify(
        () => service.setPhotoReaction(
          accessToken: 'token-123',
          placementId: 'plc-1',
          reactionType: 'FIRE',
        ),
      ).called(1);
      verify(
        () => service.removePhotoReaction(
          accessToken: 'token-123',
          placementId: 'plc-1',
        ),
      ).called(1);
    });
  });

  group('SocialRepositoryImpl', () {
    test('getConversations maps conversation list and peer details', () async {
      when(() => service.getConversations(accessToken: any(named: 'accessToken')))
          .thenAnswer(
        (_) async => const [
          ApiConversationData(
            id: 'conv-1',
            peer: ApiSocialUserData(id: 'u-2', displayName: 'Minh'),
            lastMessage: 'Đi uống trà sữa không?',
            unreadCount: 2,
          ),
        ],
      );

      final list = await socialRepository.getConversations();

      expect(list, hasLength(1));
      expect(list.first.id, 'conv-1');
      expect(list.first.peer.displayName, 'Minh');
      expect(list.first.unreadCount, 2);
    });

    test('sendMessage & recallMessage delegate properly', () async {
      when(
        () => service.sendMessage(
          accessToken: any(named: 'accessToken'),
          conversationId: any(named: 'conversationId'),
          text: any(named: 'text'),
          referencePlacementId: any(named: 'referencePlacementId'),
          clientMutationId: any(named: 'clientMutationId'),
        ),
      ).thenAnswer(
        (_) async => const ApiChatMessageData(
          id: 'msg-1',
          conversationId: 'conv-1',
          senderId: 'u-1',
          text: 'Xin chào',
          sequence: 1,
          state: 'SENT',
        ),
      );
      when(
        () => service.recallMessage(
          accessToken: any(named: 'accessToken'),
          messageId: any(named: 'messageId'),
        ),
      ).thenAnswer((_) async {});

      final sent = await socialRepository.sendMessage(
        conversationId: 'conv-1',
        text: 'Xin chào',
        clientMutationId: 'mut-msg-1',
      );
      await socialRepository.recallMessage(messageId: 'msg-1');

      expect(sent.id, 'msg-1');
      expect(sent.state, MessageState.sent);
      verify(
        () => service.recallMessage(
          accessToken: 'token-123',
          messageId: 'msg-1',
        ),
      ).called(1);
    });

    test('getUnreadSummary maps unread totals', () async {
      when(() => service.getUnreadSummary(accessToken: any(named: 'accessToken')))
          .thenAnswer(
        (_) async => const ApiUnreadSummaryData(
          conversationUnreadTotal: 5,
          notificationUnreadTotal: 1,
        ),
      );

      final summary = await socialRepository.getUnreadSummary();

      expect(summary.conversationUnreadTotal, 5);
      expect(summary.notificationUnreadTotal, 1);
    });
  });
}
