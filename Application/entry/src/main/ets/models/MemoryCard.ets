/**
 * 记忆卡片数据模型
 * 
 * 使用状态管理V2装饰器实现响应式数据模型
 * 包含卡片的所有核心数据和业务方法
 * 
 * 需求: 1.5, 1.6, 1.7, 4.9, 4.10, 6.5, 8.4, 9.1, 9.2
 */
import { IdGenerator } from '../utils/IdGenerator';
import { CardValidation } from '../utils/CardValidation';
import ReviewStatus from './ReviewStatus';

/**
 * 卡片验证结果接口
 */
export interface CardValidationResult {
  // 是否有效
  isValid: boolean;
  
  // 错误信息列表
  errors: string[];
}

/**
 * 记忆卡片类
 * 
 * @ObservedV2 装饰器标记该类为可观察类
 * @Trace 装饰器标记属性为可追踪属性，状态变化时自动触发UI更新
 */
@ObservedV2
export class MemoryCard {
  /**
   * 唯一标识符
   * 由IdGenerator自动生成
   */
  @Trace id: string;
  
  /**
   * 问题文本（必填）
   * 最大长度500字符
   */
  @Trace question: string;
  
  /**
   * 答案文本（必填）
   * 最大长度2000字符
   */
  @Trace answer: string;
  
  /**
   * 图片URI（可选）
   * 支持PNG和JPEG格式，最大5MB
   */
  @Trace imageUri: string;
  
  /**
   * 复习状态
   * NEEDS_REVIEW: 需要复习
   * MASTERED: 已掌握
   */
  @Trace reviewStatus: ReviewStatus;
  
  /**
   * 创建时间戳（毫秒）
   */
  @Trace createdAt: number;
  
  /**
   * 最后修改时间戳（毫秒）
   */
  @Trace updatedAt: number;
  
  /**
   * 最后复习时间戳（毫秒）
   * 初始值为0，表示尚未复习
   */
  @Trace lastReviewedAt: number;
  
  /**
   * 构造函数
   * 
   * @param question - 问题文本
   * @param answer - 答案文本
   * @param imageUri - 图片URI（可选，默认为空字符串）
   * 
   * @example
   * const card1 = new MemoryCard('什么是MVVM?', 'Model-View-ViewModel架构模式');
   * const card2 = new MemoryCard('问题', '答案', 'file://path/to/image.png');
   */
  constructor(
    question: string,
    answer: string,
    imageUri: string = ''
  ) {
    // 生成唯一ID
    this.id = IdGenerator.generate();
    
    // 初始化卡片内容
    this.question = question;
    this.answer = answer;
    this.imageUri = imageUri;
    
    // 初始化复习状态为需复习
    this.reviewStatus = ReviewStatus.NEEDS_REVIEW;
    
    // 初始化时间戳
    const now = Date.now();
    this.createdAt = now;
    this.updatedAt = now;
    this.lastReviewedAt = 0; // 尚未复习
  }
  
  /**
   * 更新卡片内容
   * 
   * 更新问题、答案和图片，并刷新最后修改时间戳
   * 
   * @param question - 新的问题文本
   * @param answer - 新的答案文本
   * @param imageUri - 新的图片URI
   * 
   * @example
   * card.update('新问题', '新答案', '');
   * card.update('更新问题', '更新答案', 'file://new/image.png');
   */
  update(question: string, answer: string, imageUri: string): void {
    this.question = question;
    this.answer = answer;
    this.imageUri = imageUri;
    this.updatedAt = Date.now();
  }
  
  /**
   * 更新复习状态
   * 
   * 更新卡片的复习状态，并记录复习时间和修改时间
   * 
   * @param status - 新的复习状态
   * 
   * @example
   * card.updateReviewStatus(ReviewStatus.MASTERED);
   * card.updateReviewStatus(ReviewStatus.NEEDS_REVIEW);
   */
  updateReviewStatus(status: ReviewStatus): void {
    this.reviewStatus = status;
    const now = Date.now();
    this.lastReviewedAt = now;
    this.updatedAt = now;
  }
  
  /**
   * 验证卡片数据
   * 
   * 调用CardValidation工具类验证问题和答案文本
   * 
   * @returns 验证结果对象，包含是否有效和错误信息列表
   * 
   * @example
   * const result = card.validate();
   * if (!result.isValid) {
   *   console.error('验证失败:', result.errors);
   * }
   */
  validate(): CardValidationResult {
    const errors: string[] = [];
    
    // 验证问题文本
    const questionError = CardValidation.validateQuestion(this.question);
    if (questionError.length > 0) {
      errors.push(questionError);
    }
    
    // 验证答案文本
    const answerError = CardValidation.validateAnswer(this.answer);
    if (answerError.length > 0) {
      errors.push(answerError);
    }
    
    // 验证图片URI（可选）
    const imageError = CardValidation.validateImageUri(this.imageUri);
    if (imageError.length > 0) {
      errors.push(imageError);
    }
    
    return {
      isValid: errors.length === 0,
      errors: errors
    };
  }
  
  /**
   * 检查是否有图片
   * 
   * @returns 如果卡片包含图片返回true，否则返回false
   * 
   * @example
   * if (card.hasImage()) {
   *   console.log('卡片包含图片');
   * }
   */
  hasImage(): boolean {
    return this.imageUri.length > 0;
  }
}
