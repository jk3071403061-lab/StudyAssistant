import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';
import { cardRepositoryNew } from '../data/CardRepositoryNew';
import { NavigationManager } from '../infrastructure/NavigationManager';

export interface HomeDashboardSnapshot {
  totalCards: number;
  needsReviewCards: number;
  masteredCards: number;
  todayReviewedCards: number;
  masteryRate: number;
  recentCards: MemoryCard[];
  recommendedTitle: string;
  recommendedSubtitle: string;
}

@ObservedV2
export class HomeDashboardViewModel {
  @Trace totalCards: number = 0;
  @Trace needsReviewCards: number = 0;
  @Trace masteredCards: number = 0;
  @Trace todayReviewedCards: number = 0;
  @Trace masteryRate: number = 0;
  @Trace recentCards: MemoryCard[] = [];
  @Trace recommendedTitle: string = '创建第一张记忆卡片';
  @Trace recommendedSubtitle: string = '把今天学到的概念写成问题和答案';
  @Trace isLoading: boolean = false;
  @Trace errorMessage: string = '';

  async loadDashboard(): Promise<void> {
    try {
      this.isLoading = true;
      this.errorMessage = '';
      const cards = await cardRepositoryNew.getAllCards();
      this.applySnapshot(HomeDashboardViewModel.buildSnapshot(cards, Date.now()));
    } catch (error) {
      const err = error as Error;
      this.errorMessage = err.message.length > 0 ? err.message : '学习数据加载失败';
    } finally {
      this.isLoading = false;
    }
  }

  refresh(): void {
    this.loadDashboard();
  }

  navigateToCreate(): void {
    NavigationManager.navigateToCardCreate();
  }

  navigateToQuickReview(): void {
    NavigationManager.navigateToQuickReview();
  }

  navigateToAITutor(): void {
    NavigationManager.navigateToAITutor();
  }

  navigateToCard(cardId: string): void {
    NavigationManager.navigateToCardDetail(cardId);
  }

  static buildSnapshot(cards: MemoryCard[], now: number): HomeDashboardSnapshot {
    const total = cards.length;
    const needsReview = cards.filter((card: MemoryCard) => card.reviewStatus === ReviewStatus.NEEDS_REVIEW).length;
    const mastered = cards.filter((card: MemoryCard) => card.reviewStatus === ReviewStatus.MASTERED).length;
    const todayStart = HomeDashboardViewModel.getStartOfDay(now);
    const todayReviewed = cards.filter((card: MemoryCard) => card.lastReviewedAt >= todayStart).length;
    const masteryRate = total === 0 ? 0 : Math.round(mastered / total * 100);
    const recentCards = cards.slice()
      .sort((left: MemoryCard, right: MemoryCard) => right.updatedAt - left.updatedAt)
      .slice(0, 4);

    let recommendedTitle = '创建第一张记忆卡片';
    let recommendedSubtitle = '把今天学到的概念写成问题和答案';
    if (total > 0 && needsReview > 0) {
      recommendedTitle = '开始今日复习';
      recommendedSubtitle = `还有 ${needsReview} 张卡片等待巩固`;
    } else if (total > 0) {
      recommendedTitle = '让小艺扩展知识点';
      recommendedSubtitle = '用 AI 追问例子、反例和自测题';
    }

    return {
      totalCards: total,
      needsReviewCards: needsReview,
      masteredCards: mastered,
      todayReviewedCards: todayReviewed,
      masteryRate: masteryRate,
      recentCards: recentCards,
      recommendedTitle: recommendedTitle,
      recommendedSubtitle: recommendedSubtitle
    };
  }

  private applySnapshot(snapshot: HomeDashboardSnapshot): void {
    this.totalCards = snapshot.totalCards;
    this.needsReviewCards = snapshot.needsReviewCards;
    this.masteredCards = snapshot.masteredCards;
    this.todayReviewedCards = snapshot.todayReviewedCards;
    this.masteryRate = snapshot.masteryRate;
    this.recentCards = snapshot.recentCards;
    this.recommendedTitle = snapshot.recommendedTitle;
    this.recommendedSubtitle = snapshot.recommendedSubtitle;
  }

  private static getStartOfDay(timestamp: number): number {
    const date = new Date(timestamp);
    date.setHours(0, 0, 0, 0);
    return date.getTime();
  }
}
