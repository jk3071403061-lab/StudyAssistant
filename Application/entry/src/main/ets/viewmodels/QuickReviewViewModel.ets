import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';
import { cardRepositoryNew } from '../data/CardRepositoryNew';

export interface CardDisplayParams {
  card: MemoryCard;
  scale: number;
  offsetX: number;
  offsetY: number;
  opacity: number;
  zIndex: number;
  rotation: number;
}

@ObservedV2
export class QuickReviewViewModel {
  @Trace reviewCards: MemoryCard[] = [];
  @Trace cardParams: CardDisplayParams[] = [];
  @Trace currentIndex: number = 0;
  @Trace isShowingAnswer: boolean = false;
  @Trace isAnimating: boolean = false;
  @Trace dragOffsetX: number = 0;
  @Trace dragRotation: number = 0;
  @Trace reviewedCount: number = 0;
  @Trace masteredCount: number = 0;
  @Trace isLoading: boolean = false;
  @Trace errorMessage: string = '';

  private readonly maxVisibleCards: number = 3;

  async loadReviewCards(): Promise<void> {
    try {
      this.isLoading = true;
      this.errorMessage = '';
      const allCards = await cardRepositoryNew.getAllCards();
      const dueCards = allCards.filter((card: MemoryCard) => card.reviewStatus === ReviewStatus.NEEDS_REVIEW);
      this.reviewCards = dueCards.length > 0 ? dueCards : allCards;
      this.currentIndex = 0;
      this.reviewedCount = 0;
      this.masteredCount = 0;
      this.isShowingAnswer = false;
      this.dragOffsetX = 0;
      this.dragRotation = 0;
      this.updateCardParams();
    } catch (error) {
      const err = error as Error;
      this.errorMessage = err.message.length > 0 ? err.message : '复习卡片加载失败';
      this.reviewCards = [];
      this.cardParams = [];
    } finally {
      this.isLoading = false;
    }
  }

  toggleAnswer(): void {
    this.isShowingAnswer = !this.isShowingAnswer;
  }

  updateDrag(offsetX: number): void {
    this.dragOffsetX = offsetX;
    this.dragRotation = offsetX / 10;
  }

  resetDrag(): void {
    this.dragOffsetX = 0;
    this.dragRotation = 0;
  }

  async markCurrentCard(isMastered: boolean): Promise<void> {
    const currentCard = this.reviewCards[this.currentIndex];
    if (!currentCard) {
      return;
    }

    const newStatus = isMastered ? ReviewStatus.MASTERED : ReviewStatus.NEEDS_REVIEW;
    currentCard.updateReviewStatus(newStatus);
    await cardRepositoryNew.updateCard(currentCard.id, currentCard);
    this.reviewedCount++;
    if (isMastered) {
      this.masteredCount++;
    }
  }

  moveToNextCard(): void {
    this.currentIndex++;
    this.isShowingAnswer = false;
    this.dragOffsetX = 0;
    this.dragRotation = 0;
    this.isAnimating = false;
    this.updateCardParams();
  }

  restart(): void {
    this.loadReviewCards();
  }

  get hasActiveCard(): boolean {
    return this.reviewCards.length > 0 && this.currentIndex < this.reviewCards.length;
  }

  get isComplete(): boolean {
    return this.reviewCards.length > 0 && this.currentIndex >= this.reviewCards.length;
  }

  get masteryPercent(): number {
    return this.reviewedCount === 0 ? 0 : Math.round(this.masteredCount / this.reviewedCount * 100);
  }

  private updateCardParams(): void {
    const visibleCount = Math.min(this.maxVisibleCards, this.reviewCards.length - this.currentIndex);
    const params: CardDisplayParams[] = [];
    for (let index = 0; index < visibleCount; index++) {
      params.push({
        card: this.reviewCards[this.currentIndex + index],
        scale: 1 - index * 0.05,
        offsetX: 0,
        offsetY: index * 10,
        opacity: 1 - index * 0.18,
        zIndex: visibleCount - index,
        rotation: 0
      });
    }
    this.cardParams = params;
  }
}
