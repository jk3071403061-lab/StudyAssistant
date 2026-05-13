/**
 * 导航管理器
 * 
 * 封装Navigation组件的路由操作，提供统一的页面导航接口
 * 使用NavPathStack管理页面栈，支持参数传递和页面转场动画
 * 
 * 需求: 1.8, 2.7, 3.8, 4.11, 5.4, 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7, 10.8
 */
import { ErrorHandler } from './ErrorHandler';

/**
 * 导航参数接口
 */
interface NavigationParams {
  cardId?: string;
  prefillQuestion?: string;
  prefillAnswer?: string;
}

/**
 * NavigationManager类
 * 
 * 提供应用级别的导航功能
 * 所有方法都是静态方法，可以在任何地方直接调用
 * 
 * 使用前必须先调用initialize方法初始化导航栈
 */
export class NavigationManager {
  /**
   * Navigation栈引用
   * 
   * 存储Navigation组件的NavPathStack实例
   * 必须在应用启动时通过initialize方法初始化
   */
  private static navPathStack: NavPathStack | null = null;
  
  /**
   * 页面路由名称常量
   * 
   * 定义应用中所有页面的路由名称
   * 这些名称需要与main_pages.json中注册的路由名称一致
   */
  private static readonly PAGE_HOME: string = 'HomePage';
  private static readonly PAGE_CARD_LIST: string = 'CardListPage';
  private static readonly PAGE_CARD_DETAIL: string = 'CardDetailPage';
  private static readonly PAGE_CARD_CREATE: string = 'CardCreatePage';
  private static readonly PAGE_CARD_EDIT: string = 'CardEditPage';
  private static readonly PAGE_QUICK_REVIEW: string = 'QuickReviewPage';
  private static readonly PAGE_AI_TUTOR: string = 'AITutorPage';
  
  /**
   * 初始化导航栈
   * 
   * 在应用启动时调用，设置Navigation组件的NavPathStack实例
   * 必须在使用任何导航方法之前调用
   * 
   * @param stack - Navigation组件的NavPathStack实例
   * 
   * @example
   * // 在Navigation组件中初始化
   * Navigation(this.navPathStack) {
   *   // ...
   * }
   * .onReady((context: NavDestinationContext) => {
   *   NavigationManager.initialize(context.pathStack);
   * })
   * 
   * 需求映射：
   * - 10.1: 使用Navigation组件作为根容器
   */
  static initialize(stack: NavPathStack): void {
    if (!stack) {
      ErrorHandler.logError(
        new Error('NavPathStack is null or undefined'),
        'NavigationManager.initialize'
      );
      return;
    }

    NavigationManager.navPathStack = stack;
  }
  
  /**
   * 验证导航栈是否已初始化
   * 
   * 在执行导航操作前检查navPathStack是否已设置
   * 
   * @returns 如果已初始化返回true，否则返回false
   */
  private static isInitialized(): boolean {
    if (!NavigationManager.navPathStack) {
      ErrorHandler.logError(
        new Error('NavigationManager not initialized. Call initialize() first.'),
        'NavigationManager.isInitialized'
      );
      return false;
    }
    return true;
  }
  
  /**
   * 导航到首页
   * 
   * 导航到应用首页，包含底部Tab导航（卡片、AI助手、个人中心）
   * 
   * @example
   * NavigationManager.navigateToHome();
   */
  static navigateToHome(): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    try {
      NavigationManager.navPathStack!.pushPath({ name: NavigationManager.PAGE_HOME });
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.navigateToHome'
      );
    }
  }
  
  /**
   * 导航到卡片列表页
   * 
   * 导航到应用的主页面，显示所有记忆卡片列表
   * 
   * @example
   * NavigationManager.navigateToCardList();
   * 
   * 需求映射：
   * - 10.2: 定义卡片列表页面路由
   * - 2.7: 导航到卡片列表页面
   */
  static navigateToCardList(): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    try {
      NavigationManager.navPathStack!.pushPath({ name: NavigationManager.PAGE_CARD_LIST });
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.navigateToCardList'
      );
    }
  }
  
  /**
   * 导航到卡片详情页
   * 
   * 导航到指定卡片的详情页面，显示卡片的完整信息
   * 
   * @param cardId - 卡片的唯一标识符
   * 
   * @example
   * NavigationManager.navigateToCardDetail('card_123');
   * 
   * 需求映射：
   * - 10.3: 定义卡片详情页面路由
   * - 10.6: 支持页面间参数传递
   * - 2.7: 导航到卡片详情页面
   * - 3.8: 提供查看卡片详情的功能入口
   */
  static navigateToCardDetail(cardId: string): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    // 验证cardId参数
    if (!cardId || cardId.trim().length === 0) {
      ErrorHandler.logError(
        new Error('Invalid cardId: cardId cannot be empty'),
        'NavigationManager.navigateToCardDetail'
      );
      ErrorHandler.showError('卡片ID无效');
      return;
    }
    
    try {
      const params: NavigationParams = { cardId: cardId };
      NavigationManager.navPathStack!.pushPath({
        name: NavigationManager.PAGE_CARD_DETAIL,
        param: params
      });
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.navigateToCardDetail'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }
  
  /**
   * 导航到卡片创建页
   * 
   * 导航到创建新卡片的表单页面
   * 
   * @example
   * NavigationManager.navigateToCardCreate();
   * 
   * 需求映射：
   * - 10.4: 定义卡片创建页面路由
   * - 1.8: 导航到卡片创建页面
   */
  static navigateToCardCreate(prefillQuestion: string = '', prefillAnswer: string = ''): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    try {
      if (prefillQuestion.length > 0 || prefillAnswer.length > 0) {
        const params: NavigationParams = {
          prefillQuestion: prefillQuestion,
          prefillAnswer: prefillAnswer
        };
        NavigationManager.navPathStack!.pushPath({
          name: NavigationManager.PAGE_CARD_CREATE,
          param: params
        });
      } else {
        NavigationManager.navPathStack!.pushPath({ name: NavigationManager.PAGE_CARD_CREATE });
      }
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.navigateToCardCreate'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }
  
  /**
   * 导航到卡片编辑页
   * 
   * 导航到编辑指定卡片的表单页面
   * 
   * @param cardId - 要编辑的卡片的唯一标识符
   * 
   * @example
   * NavigationManager.navigateToCardEdit('card_123');
   * 
   * 需求映射：
   * - 10.5: 定义卡片编辑页面路由
   * - 10.6: 支持页面间参数传递
   * - 3.8: 提供编辑卡片的功能入口
   * - 4.11: 导航到卡片编辑页面
   */
  static navigateToCardEdit(cardId: string): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    // 验证cardId参数
    if (!cardId || cardId.trim().length === 0) {
      ErrorHandler.logError(
        new Error('Invalid cardId: cardId cannot be empty'),
        'NavigationManager.navigateToCardEdit'
      );
      ErrorHandler.showError('卡片ID无效');
      return;
    }
    
    try {
      const params: NavigationParams = { cardId: cardId };
      NavigationManager.navPathStack!.pushPath({
        name: NavigationManager.PAGE_CARD_EDIT,
        param: params
      });
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.navigateToCardEdit'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }
  
  /**
   * 导航到快速复习页
   * 
   * 导航到层叠卡片滑动复习模式页面
   * 使用类似招聘应用的卡片滑动交互
   * 
   * @example
   * NavigationManager.navigateToQuickReview();
   */
  static navigateToQuickReview(): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    try {
      NavigationManager.navPathStack!.pushPath({ name: NavigationManager.PAGE_QUICK_REVIEW });
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.navigateToQuickReview'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }

  /**
   * 导航到 AI 助教页
   *
   * @param cardId - 可选的关联卡片ID
   */
  static navigateToAITutor(cardId: string = ''): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }

    try {
      if (cardId.trim().length > 0) {
        const params: NavigationParams = { cardId: cardId };
        NavigationManager.navPathStack!.pushPath({
          name: NavigationManager.PAGE_AI_TUTOR,
          param: params
        });
      } else {
        NavigationManager.navPathStack!.pushPath({ name: NavigationManager.PAGE_AI_TUTOR });
      }
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.navigateToAITutor'
      );
      ErrorHandler.showError('AI 助教打开失败，请重试');
    }
  }
  
  /**
   * 返回上一页
   * 
   * 从导航栈中弹出当前页面，返回到上一个页面
   * 如果当前已经是栈底页面，则不执行任何操作
   * 
   * @example
   * NavigationManager.goBack();
   * 
   * 需求映射：
   * - 10.8: 支持返回上一页面的操作
   * - 1.8: 卡片创建成功后导航回列表页面
   * - 4.11: 卡片编辑成功后返回详情页面
   * - 5.4: 卡片删除成功后导航回列表页面
   */
  static goBack(): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    try {
      // 检查是否可以返回（栈中是否有多个页面）
      if (NavigationManager.navPathStack!.size() > 1) {
        NavigationManager.navPathStack!.pop();
      } else {
        // 已经是栈底页面，记录日志但不显示错误
        ErrorHandler.logError(
          new Error('Cannot go back: already at root page'),
          'NavigationManager.goBack'
        );
      }
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.goBack'
      );
    }
  }
  
  /**
   * 返回到根页面
   * 
   * 清空导航栈，返回到应用的根页面（卡片列表页）
   * 
   * @example
   * NavigationManager.goBackToRoot();
   * 
   * 需求映射：
   * - 10.8: 支持返回操作
   * - 5.4: 卡片删除成功后导航回列表页面
   */
  static goBackToRoot(): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    try {
      NavigationManager.navPathStack!.clear();
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.goBackToRoot'
      );
    }
  }
  
  /**
   * 替换当前页面
   * 
   * 用新页面替换当前页面，不增加导航栈深度
   * 适用于登录后跳转、表单提交成功后跳转等场景
   * 
   * @param pageName - 新页面的路由名称
   * @param params - 可选的页面参数对象
   * 
   * @example
   * // 替换为卡片列表页
   * NavigationManager.replaceCurrent('CardListPage');
   * 
   * // 替换为卡片详情页并传递参数
   * NavigationManager.replaceCurrent('CardDetailPage', { cardId: 'card_123' });
   * 
   * 需求映射：
   * - 10.7: 支持页面转场动画
   * - 1.8: 卡片创建成功后导航回列表页面（可选实现方式）
   */
  static replaceCurrent(pageName: string, params?: NavigationParams): void {
    if (!NavigationManager.isInitialized()) {
      return;
    }
    
    // 验证pageName参数
    if (!pageName || pageName.trim().length === 0) {
      ErrorHandler.logError(
        new Error('Invalid pageName: pageName cannot be empty'),
        'NavigationManager.replaceCurrent'
      );
      return;
    }
    
    try {
      // 先弹出当前页面
      if (NavigationManager.navPathStack!.size() > 0) {
        NavigationManager.navPathStack!.pop();
      }
      
      // 再推入新页面
      if (params) {
        NavigationManager.navPathStack!.pushPath({ name: pageName, param: params });
      } else {
        NavigationManager.navPathStack!.pushPath({ name: pageName });
      }
    } catch (error) {
      ErrorHandler.logError(
        error as Error,
        'NavigationManager.replaceCurrent'
      );
      ErrorHandler.showError('页面跳转失败，请重试');
    }
  }
}
