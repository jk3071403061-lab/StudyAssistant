/**
 * 卡片表单视图模型
 * 
 * 管理卡片创建和编辑表单的状态、验证和提交逻辑
 * 支持创建模式和编辑模式，处理表单字段验证和图片选择
 * 
 * 需求: 1.1, 1.2, 1.3, 1.4, 1.5, 1.8, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8, 4.9, 4.10, 4.11, 8.5, 8.6, 9.1, 9.2, 9.8
 */
import { MemoryCard } from '../models/MemoryCard';
import { cardRepositoryNew } from '../data/CardRepositoryNew';
import { CardValidation } from '../utils/CardValidation';
import { ImageManager } from '../data/ImageManager';
import { NavigationManager } from '../infrastructure/NavigationManager';
import { ErrorHandler } from '../infrastructure/ErrorHandler';

/**
 * CardFormViewModel类
 * 
 * 使用状态管理V2装饰器实现响应式视图模型
 * 提供卡片表单的业务逻辑，支持创建和编辑两种模式
 * 
 * @ObservedV2 装饰器标记该类为可观察类
 * @Trace 装饰器标记属性为可追踪属性，状态变化时自动触发UI更新
 */
@ObservedV2
export class CardFormViewModel {
  /**
   * 表单字段 - 问题文本
   * 绑定到问题输入框
   */
  @Trace questionText: string = '';
  
  /**
   * 表单字段 - 答案文本
   * 绑定到答案输入框
   */
  @Trace answerText: string = '';
  
  /**
   * 表单字段 - 图片URI
   * 存储选中图片的URI，可选字段
   */
  @Trace imageUri: string = '';
  
  /**
   * 验证错误 - 问题文本错误信息
   * 显示在问题输入框下方
   */
  @Trace questionError: string = '';
  
  /**
   * 验证错误 - 答案文本错误信息
   * 显示在答案输入框下方
   */
  @Trace answerError: string = '';
  
  /**
   * 验证错误 - 图片错误信息
   * 显示在图片选择区域
   */
  @Trace imageError: string = '';
  
  /**
   * 提交状态标识
   * true: 正在提交，禁用提交按钮
   * false: 未提交，允许提交
   */
  @Trace isSubmitting: boolean = false;
  
  /**
   * 编辑模式标识
   * true: 编辑模式
   * false: 创建模式
   */
  @Trace isEditMode: boolean = false;
  
  /**
   * 编辑中的卡片ID
   * 仅在编辑模式下有效
   */
  @Trace editingCardId: string = '';
  
  /**
   * 初始化表单（编辑模式）
   * 
   * 从CardRepository加载卡片数据并填充到表单字段
   * 在编辑页面进入时调用此方法
   * 支持从云端异步加载数据
   * 
   * @param cardId - 要编辑的卡片的唯一标识符
   * 
   * @example
   * const viewModel = new CardFormViewModel();
   * await viewModel.initializeForEdit('card_123');
   */
  async initializeForEdit(cardId: string): Promise<void> {
    try {
      // 验证卡片ID是否有效
      if (!cardId || cardId.trim().length === 0) {
        ErrorHandler.logError(
          new Error('Invalid card ID: empty or null'),
          'CardFormViewModel.initializeForEdit'
        );
        ErrorHandler.showError('卡片ID无效');
        NavigationManager.goBack();
        return;
      }
      
      // 从仓库获取卡片（异步）
      const card = await cardRepositoryNew.getCardById(cardId);
      
      // 检查卡片是否存在
      if (!card) {
        ErrorHandler.logError(
          new Error(`Card not found: ${cardId}`),
          'CardFormViewModel.initializeForEdit'
        );
        ErrorHandler.showError('卡片不存在或已被删除');
        NavigationManager.goBack();
        return;
      }
      
      // 设置编辑模式
      this.isEditMode = true;
      this.editingCardId = cardId;
      
      // 填充表单字段
      this.questionText = card.question;
      this.answerText = card.answer;
      this.imageUri = card.imageUri;
      
      // 清空错误信息
      this.questionError = '';
      this.answerError = '';
      this.imageError = '';
      
    } catch (error) {
      // 捕获所有未预期的错误
      ErrorHandler.handleDataError(
        'CardFormViewModel.initializeForEdit',
        error as Error
      );
      NavigationManager.goBack();
    }
  }
  
  /**
   * 验证问题文本
   * 
   * 调用CardValidation验证问题文本
   * 更新questionError状态
   * 
   * @returns 验证是否通过
   * 
   * @example
   * const viewModel = new CardFormViewModel();
   * viewModel.questionText = '这是一个问题';
   * const isValid = viewModel.validateQuestion();
   */
  validateQuestion(): boolean {
    this.questionError = CardValidation.validateQuestion(this.questionText);
    return this.questionError.length === 0;
  }
  
  /**
   * 验证答案文本
   * 
   * 调用CardValidation验证答案文本
   * 更新answerError状态
   * 
   * @returns 验证是否通过
   * 
   * @example
   * const viewModel = new CardFormViewModel();
   * viewModel.answerText = '这是一个答案';
   * const isValid = viewModel.validateAnswer();
   */
  validateAnswer(): boolean {
    this.answerError = CardValidation.validateAnswer(this.answerText);
    return this.answerError.length === 0;
  }
  
  /**
   * 选择图片
   * 
   * 调用ImageManager打开系统图片选择器
   * 用户选择图片后更新imageUri状态
   * 
   * @example
   * const viewModel = new CardFormViewModel();
   * await viewModel.selectImage();
   */
  async selectImage(): Promise<void> {
    try {
      // 调用图片选择器
      const uri = await ImageManager.selectImage();
      
      // 检查用户是否选择了图片
      if (uri && uri.length > 0) {
        // 更新图片URI
        this.imageUri = uri;
        // 清空图片错误信息
        this.imageError = '';
      }
      
    } catch (error) {
      // 捕获图片选择错误
      ErrorHandler.logError(
        error as Error,
        'CardFormViewModel.selectImage'
      );
      ErrorHandler.showError('图片选择失败，请重试');
    }
  }
  
  /**
   * 移除图片
   * 
   * 清空imageUri字段，移除已选择的图片
   * 
   * @example
   * const viewModel = new CardFormViewModel();
   * viewModel.removeImage();
   */
  removeImage(): void {
    this.imageUri = '';
    this.imageError = '';
  }
  
  /**
   * 验证图片大小
   * 
   * 调用ImageManager验证图片文件大小
   * 
   * @param fileSize - 图片文件大小（字节）
   * @returns 验证是否通过
   * 
   * @example
   * const viewModel = new CardFormViewModel();
   * const fileSize = 3 * 1024 * 1024; // 3MB
   * const isValid = viewModel.validateImageSize(fileSize);
   */
  validateImageSize(fileSize: number): boolean {
    const isValid = ImageManager.validateImageSize(fileSize);
    
    if (!isValid) {
      this.imageError = '图片大小不能超过5MB';
      ErrorHandler.showError('图片大小不能超过5MB');
    } else {
      this.imageError = '';
    }
    
    return isValid;
  }
  
  /**
   * 提交表单
   * 
   * 验证所有字段，验证通过后调用saveCard保存卡片
   * 提交期间禁用提交按钮，防止重复提交
   * 
   * @example
   * const viewModel = new CardFormViewModel();
   * viewModel.questionText = '问题';
   * viewModel.answerText = '答案';
   * viewModel.submitForm();
   */
  async submitForm(): Promise<void> {
    try {
      // 检查是否正在提交
      if (this.isSubmitting) {
        return;
      }
      
      // 验证所有字段
      const isQuestionValid = this.validateQuestion();
      const isAnswerValid = this.validateAnswer();
      
      // 如果验证失败，不提交
      if (!isQuestionValid || !isAnswerValid) {
        ErrorHandler.showError('请检查输入内容');
        return;
      }
      
      // 标记为提交中
      this.isSubmitting = true;
      
      // 保存卡片
      const success = await this.saveCard();
      
      // 重置提交状态
      this.isSubmitting = false;
      
      // 如果保存失败，不导航
      if (!success) {
        return;
      }
      
    } catch (error) {
      // 捕获所有未预期的错误
      this.isSubmitting = false;
      ErrorHandler.handleDataError(
        'CardFormViewModel.submitForm',
        error as Error
      );
    }
  }
  
  /**
   * 保存卡片（私有方法）
   * 
   * 根据isEditMode决定创建新卡片或更新现有卡片
   * 保存成功后导航回相应页面
   * 
   * @returns 保存是否成功
   * 
   * @private
   */
  private async saveCard(): Promise<boolean> {
    try {
      if (this.isEditMode) {
        // 编辑模式：更新现有卡片
        return await this.updateExistingCard();
      } else {
        // 创建模式：创建新卡片
        return await this.createNewCard();
      }
    } catch (error) {
      ErrorHandler.handleDataError(
        'CardFormViewModel.saveCard',
        error as Error
      );
      return false;
    }
  }
  
  /**
   * 创建新卡片（私有方法）
   * 
   * 创建MemoryCard实例并添加到CardRepository
   * 创建成功后导航回列表页面
   * 
   * @returns 创建是否成功
   * 
   * @private
   */
  private async createNewCard(): Promise<boolean> {
    try {
      // 创建新卡片实例
      const card = new MemoryCard(
        this.questionText.trim(),
        this.answerText.trim(),
        this.imageUri
      );
      
      // 验证卡片数据
      const validationResult = card.validate();
      if (!validationResult.isValid) {
        ErrorHandler.logError(
          new Error(`Card validation failed: ${validationResult.errors.join(', ')}`),
          'CardFormViewModel.createNewCard'
        );
        ErrorHandler.showError('卡片数据验证失败');
        return false;
      }
      
      // 添加到仓库
      const cardId = await cardRepositoryNew.addCard(card);
      
      // 检查是否成功添加
      if (!cardId || cardId.length === 0) {
        ErrorHandler.logError(
          new Error('Failed to add card to repository'),
          'CardFormViewModel.createNewCard'
        );
        ErrorHandler.showError('卡片创建失败，请重试');
        return false;
      }
      
      // 创建成功，导航回列表页面
      NavigationManager.goBack();
      return true;
      
    } catch (error) {
      ErrorHandler.handleDataError(
        'CardFormViewModel.createNewCard',
        error as Error
      );
      return false;
    }
  }
  
  /**
   * 更新现有卡片（私有方法）
   * 
   * 从CardRepository获取卡片，更新其内容，并保存回仓库
   * 更新成功后导航回详情页面
   * 
   * @returns 更新是否成功
   * 
   * @private
   */
  private async updateExistingCard(): Promise<boolean> {
    try {
      // 验证编辑卡片ID是否有效
      if (!this.editingCardId || this.editingCardId.length === 0) {
        ErrorHandler.logError(
          new Error('Invalid editing card ID'),
          'CardFormViewModel.updateExistingCard'
        );
        ErrorHandler.showError('卡片ID无效');
        return false;
      }
      
      // 从仓库获取卡片
      const card = await cardRepositoryNew.getCardById(this.editingCardId);
      
      // 检查卡片是否存在
      if (!card) {
        ErrorHandler.logError(
          new Error(`Card not found: ${this.editingCardId}`),
          'CardFormViewModel.updateExistingCard'
        );
        ErrorHandler.showError('卡片不存在或已被删除');
        return false;
      }
      
      // 更新卡片内容
      card.update(
        this.questionText.trim(),
        this.answerText.trim(),
        this.imageUri
      );
      
      // 验证更新后的卡片数据
      const validationResult = card.validate();
      if (!validationResult.isValid) {
        ErrorHandler.logError(
          new Error(`Card validation failed: ${validationResult.errors.join(', ')}`),
          'CardFormViewModel.updateExistingCard'
        );
        ErrorHandler.showError('卡片数据验证失败');
        return false;
      }
      
      // 保存更新后的卡片到仓库
      const success = await cardRepositoryNew.updateCard(this.editingCardId, card);
      
      // 检查更新是否成功
      if (!success) {
        ErrorHandler.logError(
          new Error(`Failed to update card in repository: ${this.editingCardId}`),
          'CardFormViewModel.updateExistingCard'
        );
        ErrorHandler.showError('卡片更新失败，请重试');
        return false;
      }
      
      // 更新成功，导航回详情页面
      NavigationManager.goBack();
      return true;
      
    } catch (error) {
      ErrorHandler.handleDataError(
        'CardFormViewModel.updateExistingCard',
        error as Error
      );
      return false;
    }
  }
}
