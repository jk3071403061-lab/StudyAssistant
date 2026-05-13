/**
 * 卡片列表视图模型
 * 
 * 管理卡片列表的状态和业务逻辑
 * 负责加载卡片、筛选卡片和导航操作
 * 
 * 需求: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 8.5, 8.6, 9.1, 9.2, 9.8
 */
import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';
import { cardRepositoryNew } from '../data/CardRepositoryNew';
import { NavigationManager } from '../infrastructure/NavigationManager';
import { ErrorHandler } from '../infrastructure/ErrorHandler';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = '[CardListViewModel]';
const HILOG_DOMAIN = 0x0000;

/**
 * CardListViewModel类
 * 
 * 使用状态管理V2装饰器实现响应式视图模型
 * 提供卡片列表管理的业务逻辑
 * 
 * @ObservedV2 装饰器标记该类为可观察类
 * @Trace 装饰器标记属性为可追踪属性，状态变化时自动触发UI更新
 */
@ObservedV2
export class CardListViewModel {
  /**
   * 卡片列表
   * 存储当前显示的所有卡片
   */
  @Trace cards: MemoryCard[] = [];
  
  /**
   * 加载状态
   * 指示是否正在加载数据
   */
  @Trace isLoading: boolean = false;
  
  /**
   * 错误信息
   * 存储加载或操作失败时的错误信息
   */
  @Trace errorMessage: string = '';
  
  /**
   * 加载所有卡片
   * 
   * 从CardRepository加载所有卡片并更新列表状态
   * 包含加载状态管理和错误处理
   * 支持从云端异步加载数据
   * 
   * @example
   * const viewModel = new CardListViewModel();
   * await viewModel.loadCards();
   */
  async loadCards(): Promise<void> {
    try {
      // 设置加载状态
      this.isLoading = true;
      this.errorMessage = '';
      
      hilog.info(HILOG_DOMAIN, TAG, '开始加载卡片...');
      
      // 从仓库加载所有卡片（异步）
      this.cards = await cardRepositoryNew.getAllCards();
      
      hilog.info(HILOG_DOMAIN, TAG, '加载完成，共 %{public}d 张卡片', this.cards.length);
      
      // 加载完成，重置加载状态
      this.isLoading = false;
      
    } catch (error) {
      // 处理加载错误
      this.isLoading = false;
      this.errorMessage = '加载卡片失败，请重试';
      
      hilog.error(HILOG_DOMAIN, TAG, '加载失败: %{public}s', JSON.stringify(error));
      
      ErrorHandler.handleDataError(
        'CardListViewModel.loadCards',
        error as Error
      );
    }
  }
  
  /**
   * 根据复习状态筛选卡片
   * 
   * 从CardRepository获取指定复习状态的卡片并更新列表
   * 支持从云端异步查询数据
   * 
   * @param status - 复习状态（NEEDS_REVIEW 或 MASTERED）
   * 
   * @example
   * // 筛选需要复习的卡片
   * await viewModel.filterCardsByStatus(ReviewStatus.NEEDS_REVIEW);
   * 
   * // 筛选已掌握的卡片
   * await viewModel.filterCardsByStatus(ReviewStatus.MASTERED);
   */
  async filterCardsByStatus(status: ReviewStatus): Promise<void> {
    try {
      // 设置加载状态
      this.isLoading = true;
      this.errorMessage = '';
      
      hilog.info(HILOG_DOMAIN, TAG, '开始筛选卡片，状态: %{public}d', status);
      
      // 从仓库获取指定状态的卡片（异步）
      this.cards = await cardRepositoryNew.getCardsByStatus(status);
      
      hilog.info(HILOG_DOMAIN, TAG, '筛选完成，共 %{public}d 张卡片', this.cards.length);
      
      // 加载完成，重置加载状态
      this.isLoading = false;
      
    } catch (error) {
      // 处理筛选错误
      this.isLoading = false;
      this.errorMessage = '筛选卡片失败，请重试';
      
      hilog.error(HILOG_DOMAIN, TAG, '筛选失败: %{public}s', JSON.stringify(error));
      
      ErrorHandler.handleDataError(
        'CardListViewModel.filterCardsByStatus',
        error as Error
      );
    }
  }
  
  /**
   * 导航到卡片详情页
   * 
   * 调用NavigationManager导航到指定卡片的详情页面
   * 
   * @param cardId - 卡片的唯一标识符
   * 
   * @example
   * viewModel.navigateToDetail('card_123');
   */
  navigateToDetail(cardId: string): void {
    try {
      // 验证卡片ID是否有效
      if (!cardId || cardId.trim().length === 0) {
        ErrorHandler.logError(
          new Error('Invalid card ID: empty or null'),
          'CardListViewModel.navigateToDetail'
        );
        ErrorHandler.showError('卡片ID无效');
        return;
      }
      
      // 调用导航管理器导航到详情页
      NavigationManager.navigateToCardDetail(cardId);
      
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'CardListViewModel.navigateToDetail'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }
  
  /**
   * 导航到卡片创建页
   * 
   * 调用NavigationManager导航到创建新卡片的页面
   * 
   * @example
   * viewModel.navigateToCreate();
   */
  navigateToCreate(): void {
    try {
      // 调用导航管理器导航到创建页
      NavigationManager.navigateToCardCreate();
      
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'CardListViewModel.navigateToCreate'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }
  
  /**
   * 刷新卡片列表
   * 
   * 重新加载所有卡片，用于页面返回或手动刷新场景
   * 支持异步加载
   * 
   * @example
   * // 在页面onPageShow生命周期中调用
   * await viewModel.refreshList();
   */
  async refreshList(): Promise<void> {
    // 刷新列表就是重新加载所有卡片
    await this.loadCards();
  }
}
