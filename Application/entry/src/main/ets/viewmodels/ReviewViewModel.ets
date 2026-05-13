/**
 * 复习视图模型
 * 
 * 管理复习流程和状态标记
 * 负责处理卡片复习状态的更新逻辑
 * 
 * 需求: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6, 8.5, 8.6, 9.1, 9.2, 9.8
 */
import { cardRepositoryNew } from '../data/CardRepositoryNew';
import ReviewStatus from '../models/ReviewStatus';
import { ErrorHandler } from '../infrastructure/ErrorHandler';

/**
 * ReviewViewModel类
 * 
 * 使用状态管理V2装饰器实现响应式视图模型
 * 提供复习状态标记的业务逻辑
 * 
 * @ObservedV2 装饰器标记该类为可观察类
 * @Trace 装饰器标记属性为可追踪属性，状态变化时自动触发UI更新
 */
@ObservedV2
export class ReviewViewModel {
  /**
   * 当前卡片ID
   * 用于标识正在复习的卡片
   */
  @Trace currentCardId: string = '';
  
  /**
   * 复习状态
   * 当前卡片的复习状态（NEEDS_REVIEW 或 MASTERED）
   */
  @Trace reviewStatus: ReviewStatus = ReviewStatus.NEEDS_REVIEW;
  
  /**
   * 标记为已掌握
   * 
   * 将当前卡片的复习状态更新为已掌握
   * 用户点击"会了"按钮时调用此方法
   * 
   * @example
   * const reviewVM = new ReviewViewModel();
   * reviewVM.currentCardId = 'card_123';
   * reviewVM.markAsMastered();
   */
  async markAsMastered(): Promise<void> {
    await this.updateReviewStatus(ReviewStatus.MASTERED);
  }
  
  /**
   * 标记为需复习
   * 
   * 将当前卡片的复习状态更新为需复习
   * 用户点击"还需复习"按钮时调用此方法
   * 
   * @example
   * const reviewVM = new ReviewViewModel();
   * reviewVM.currentCardId = 'card_123';
   * reviewVM.markAsNeedsReview();
   */
  async markAsNeedsReview(): Promise<void> {
    await this.updateReviewStatus(ReviewStatus.NEEDS_REVIEW);
  }
  
  /**
   * 更新复习状态（私有方法）
   * 
   * 从CardRepository获取卡片，更新其复习状态，并保存回仓库
   * 包含完整的错误处理逻辑
   * 
   * @param status - 新的复习状态
   * 
   * @private
   */
  private async updateReviewStatus(status: ReviewStatus): Promise<void> {
    try {
      // 验证卡片ID是否有效
      if (!this.currentCardId || this.currentCardId.length === 0) {
        ErrorHandler.logError(
          new Error('Invalid card ID: empty or null'),
          'ReviewViewModel.updateReviewStatus'
        );
        ErrorHandler.showError('卡片ID无效，无法更新状态');
        return;
      }
      
      // 从仓库获取卡片
      const card = await cardRepositoryNew.getCardById(this.currentCardId);
      
      // 检查卡片是否存在
      if (!card) {
        ErrorHandler.logError(
          new Error(`Card not found: ${this.currentCardId}`),
          'ReviewViewModel.updateReviewStatus'
        );
        ErrorHandler.showError('卡片不存在或已被删除');
        return;
      }
      
      // 更新卡片的复习状态
      card.updateReviewStatus(status);
      
      // 保存更新后的卡片到仓库
      const success = await cardRepositoryNew.updateCard(this.currentCardId, card);
      
      // 检查更新是否成功
      if (!success) {
        ErrorHandler.logError(
          new Error(`Failed to update card in repository: ${this.currentCardId}`),
          'ReviewViewModel.updateReviewStatus'
        );
        ErrorHandler.showError('状态更新失败，请重试');
        return;
      }
      
      // 更新本地状态（触发UI更新）
      this.reviewStatus = status;
      
    } catch (error) {
      // 捕获所有未预期的错误
      ErrorHandler.handleDataError(
        'ReviewViewModel.updateReviewStatus',
        error as Error
      );
    }
  }
}
