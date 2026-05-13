import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';
import { cardRepositoryNew } from '../data/CardRepositoryNew';

@ObservedV2
export class ProfileViewModel {
  @Trace totalCards: number = 0;
  @Trace masteredCards: number = 0;
  @Trace needsReviewCards: number = 0;
  @Trace todayReviewedCards: number = 0;
  @Trace masteryRate: number = 0;
  @Trace isLoading: boolean = false;
  @Trace statusMessage: string = '';

  async loadStatistics(): Promise<void> {
    try {
      this.isLoading = true;
      const allCards = await cardRepositoryNew.getAllCards();
      this.applyCards(allCards);
      this.statusMessage = '';
    } catch (error) {
      const err = error as Error;
      this.statusMessage = err.message.length > 0 ? err.message : '统计数据加载失败';
    } finally {
      this.isLoading = false;
    }
  }

  refresh(): void {
    this.loadStatistics();
  }

  clearLocalCache(): void {
    cardRepositoryNew.clearAll();
    this.totalCards = 0;
    this.masteredCards = 0;
    this.needsReviewCards = 0;
    this.todayReviewedCards = 0;
    this.masteryRate = 0;
    this.statusMessage = '本地缓存已清除，云端数据不会受影响';
  }

  private applyCards(cards: MemoryCard[]): void {
    this.totalCards = cards.length;
    this.masteredCards = cards.filter((card: MemoryCard) => card.reviewStatus === ReviewStatus.MASTERED).length;
    this.needsReviewCards = cards.filter((card: MemoryCard) => card.reviewStatus === ReviewStatus.NEEDS_REVIEW).length;
    this.todayReviewedCards = cards.filter((card: MemoryCard) => card.lastReviewedAt >= ProfileViewModel.getStartOfDay()).length;
    this.masteryRate = this.totalCards === 0 ? 0 : Math.round(this.masteredCards / this.totalCards * 100);
  }

  private static getStartOfDay(): number {
    const date = new Date();
    date.setHours(0, 0, 0, 0);
    return date.getTime();
  }
}
