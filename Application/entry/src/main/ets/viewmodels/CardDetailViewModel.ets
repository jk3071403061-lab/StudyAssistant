/**
 * 卡片详情视图模型
 * 
 * 管理卡片详情展示、翻转动画和卡片操作（编辑、删除）
 * 集成AnimationController实现翻转效果，集成NavigationManager实现页面跳转
 * 
 * 需求: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8, 3.9, 5.1, 5.2, 5.3, 5.4, 5.5, 8.5, 8.6, 9.1, 9.2, 9.8
 */
import { MemoryCard } from '../models/MemoryCard';
import { cardRepositoryNew } from '../data/CardRepositoryNew';
import { AnimationController } from '../infrastructure/AnimationController';
import { NavigationManager } from '../infrastructure/NavigationManager';
import { ErrorHandler } from '../infrastructure/ErrorHandler';
import { promptAction } from '@kit.ArkUI';

/**
 * CardDetailViewModel类
 * 
 * 使用状态管理V2装饰器实现响应式视图模型
 * 提供卡片详情展示、翻转动画和卡片操作的业务逻辑
 * 
 * @ObservedV2 装饰器标记该类为可观察类
 * @Trace 装饰器标记属性为可追踪属性，状态变化时自动触发UI更新
 */
@ObservedV2
export class CardDetailViewModel {
  /**
   * 当前卡片
   * 存储正在展示的卡片数据
   */
  @Trace currentCard: MemoryCard | null = null;
  
  /**
   * 是否显示答案面
   * true: 显示答案面
   * false: 显示问题面
   */
  @Trace isShowingAnswer: boolean = false;
  
  /**
   * 翻转动画进行中
   * 用于防止动画执行期间重复触发翻转
   */
  @Trace isFlipping: boolean = false;
  
  /**
   * 旋转角度
   * 用于控制卡片的3D旋转变换
   * 0度: 显示问题面
   * 180度: 显示答案面
   * 360度: 回到问题面（会重置为0度）
   */
  @Trace rotationAngle: number = 0;
  
  /**
   * 加载卡片数据
   * 
   * 从CardRepository根据ID加载卡片数据
   * 在页面进入时调用此方法
   * 
   * @param cardId - 卡片的唯一标识符
   * 
   * @example
   * const viewModel = new CardDetailViewModel();
   * viewModel.loadCard('card_123');
   */
  async loadCard(cardId: string): Promise<void> {
    try {
      // 验证卡片ID是否有效
      if (!cardId || cardId.trim().length === 0) {
        ErrorHandler.logError(
          new Error('Invalid card ID: empty or null'),
          'CardDetailViewModel.loadCard'
        );
        ErrorHandler.showError('卡片ID无效');
        NavigationManager.goBack();
        return;
      }
      
      // 从仓库获取卡片
      const card = await cardRepositoryNew.getCardById(cardId);
      
      // 检查卡片是否存在
      if (!card) {
        ErrorHandler.logError(
          new Error(`Card not found: ${cardId}`),
          'CardDetailViewModel.loadCard'
        );
        ErrorHandler.showError('卡片不存在或已被删除');
        NavigationManager.goBack();
        return;
      }
      
      // 更新当前卡片状态
      this.currentCard = card;
      
      // 重置显示状态
      this.isShowingAnswer = false;
      this.rotationAngle = 0;
      this.isFlipping = false;
      
    } catch (error) {
      // 捕获所有未预期的错误
      ErrorHandler.handleDataError(
        'CardDetailViewModel.loadCard',
        error as Error
      );
      NavigationManager.goBack();
    }
  }
  
  /**
   * 执行翻转动画
   * 
   * 调用AnimationController执行卡片翻转动画
   * 动画完成后切换isShowingAnswer状态
   * 动画执行期间禁止重复触发
   * 
   * @example
   * const viewModel = new CardDetailViewModel();
   * viewModel.flipCard();
   */
  flipCard(): void {
    try {
      // 检查是否正在执行动画
      if (this.isFlipping) {
        return;
      }
      
      // 标记动画开始
      this.isFlipping = true;
      
      // 执行翻转动画
      AnimationController.executeFlipAnimation(
        this.rotationAngle,
        (angle: number) => {
          // 更新旋转角度
          this.rotationAngle = angle;
          
          // 在翻转中点（90度）切换显示内容
          // 当角度从0到180时，在90度切换到答案面
          // 当角度从180到360时，在270度切换到问题面
          if (angle === 180) {
            this.isShowingAnswer = true;
          } else if (angle === 360) {
            this.isShowingAnswer = false;
            // 重置角度为0，避免角度值无限增长
            this.rotationAngle = 0;
          }
        },
        () => {
          // 动画完成，恢复交互能力
          this.isFlipping = false;
        }
      );
      
    } catch (error) {
      // 动画执行失败时的错误处理
      ErrorHandler.logError(
        error as Error,
        'CardDetailViewModel.flipCard'
      );
      
      // 降级处理：直接切换状态（无动画）
      this.isShowingAnswer = !this.isShowingAnswer;
      this.isFlipping = false;
    }
  }
  
  /**
   * 导航到编辑页面
   * 
   * 调用NavigationManager导航到卡片编辑页面
   * 传递当前卡片ID作为参数
   * 
   * @example
   * const viewModel = new CardDetailViewModel();
   * viewModel.navigateToEdit();
   */
  navigateToEdit(): void {
    try {
      // 检查当前卡片是否存在
      if (!this.currentCard) {
        ErrorHandler.logError(
          new Error('Cannot navigate to edit: currentCard is null'),
          'CardDetailViewModel.navigateToEdit'
        );
        ErrorHandler.showError('卡片数据无效');
        return;
      }
      
      // 导航到编辑页面
      NavigationManager.navigateToCardEdit(this.currentCard.id);
      
    } catch (error) {
      // 捕获导航错误
      ErrorHandler.logError(
        error as Error,
        'CardDetailViewModel.navigateToEdit'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }
  
  /**
   * 删除卡片
   * 
   * 显示删除确认对话框
   * 用户确认后调用confirmDelete方法执行删除
   * 
   * @example
   * const viewModel = new CardDetailViewModel();
   * viewModel.deleteCard();
   */
  deleteCard(): void {
    try {
      // 检查当前卡片是否存在
      if (!this.currentCard) {
        ErrorHandler.logError(
          new Error('Cannot delete: currentCard is null'),
          'CardDetailViewModel.deleteCard'
        );
        ErrorHandler.showError('卡片数据无效');
        return;
      }
      
      // 显示删除确认对话框
      promptAction.showDialog({
        title: '确认删除',
        message: '确定要删除这张卡片吗？删除后无法恢复。',
        buttons: [
          {
            text: '取消',
            color: '#000000'
          },
          {
            text: '删除',
            color: '#FF0000'
          }
        ]
      }).then((result) => {
        // result.index: 0表示取消，1表示删除
        if (result.index === 1) {
          this.confirmDelete();
        }
      }).catch((error: Error) => {
        ErrorHandler.logError(
          error,
          'CardDetailViewModel.deleteCard.showDialog'
        );
      });
      
    } catch (error) {
      // 捕获对话框显示错误
      ErrorHandler.logError(
        error as Error,
        'CardDetailViewModel.deleteCard'
      );
      ErrorHandler.showError('操作失败，请重试');
    }
  }
  
  /**
   * 确认删除
   * 
   * 从CardRepository删除卡片
   * 删除成功后导航回列表页面
   * 
   * @private
   */
  async confirmDelete(): Promise<void> {
    try {
      // 检查当前卡片是否存在
      if (!this.currentCard) {
        ErrorHandler.logError(
          new Error('Cannot confirm delete: currentCard is null'),
          'CardDetailViewModel.confirmDelete'
        );
        ErrorHandler.showError('卡片数据无效');
        return;
      }
      
      // 从仓库删除卡片
      const success = await cardRepositoryNew.deleteCard(this.currentCard.id);
      
      // 检查删除是否成功
      if (!success) {
        ErrorHandler.logError(
          new Error(`Failed to delete card: ${this.currentCard.id}`),
          'CardDetailViewModel.confirmDelete'
        );
        ErrorHandler.showError('删除失败，请重试');
        return;
      }
      
      // 删除成功，导航回列表页面
      NavigationManager.goBack();
      
    } catch (error) {
      // 捕获所有未预期的错误
      ErrorHandler.handleDataError(
        'CardDetailViewModel.confirmDelete',
        error as Error
      );
    }
  }
}
