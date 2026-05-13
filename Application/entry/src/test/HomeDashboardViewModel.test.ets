import { describe, it, expect } from '@ohos/hypium';
import { MemoryCard } from '../main/ets/models/MemoryCard';
import ReviewStatus from '../main/ets/models/ReviewStatus';
import { HomeDashboardViewModel } from '../main/ets/viewmodels/HomeDashboardViewModel';

export default function homeDashboardViewModelTest() {
  describe('HomeDashboardViewModel', () => {
    it('should build empty dashboard snapshot', 0, () => {
      const snapshot = HomeDashboardViewModel.buildSnapshot([], Date.now());

      expect(snapshot.totalCards).assertEqual(0);
      expect(snapshot.needsReviewCards).assertEqual(0);
      expect(snapshot.masteryRate).assertEqual(0);
      expect(snapshot.recommendedTitle).assertEqual('创建第一张记忆卡片');
    });

    it('should count review status and today progress', 0, () => {
      const now = new Date('2026-05-13T10:00:00').getTime();
      const masteredCard = new MemoryCard('MVVM 是什么', 'Model View ViewModel');
      masteredCard.reviewStatus = ReviewStatus.MASTERED;
      masteredCard.lastReviewedAt = now;

      const reviewCard = new MemoryCard('ArkTS 状态管理V2', '@ObservedV2 和 @Trace');
      reviewCard.reviewStatus = ReviewStatus.NEEDS_REVIEW;
      reviewCard.lastReviewedAt = now - 2 * 24 * 60 * 60 * 1000;

      const snapshot = HomeDashboardViewModel.buildSnapshot([masteredCard, reviewCard], now);

      expect(snapshot.totalCards).assertEqual(2);
      expect(snapshot.masteredCards).assertEqual(1);
      expect(snapshot.needsReviewCards).assertEqual(1);
      expect(snapshot.todayReviewedCards).assertEqual(1);
      expect(snapshot.masteryRate).assertEqual(50);
      expect(snapshot.recommendedTitle).assertEqual('开始今日复习');
    });
  });
}
