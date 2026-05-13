/**
 * 错误处理器
 * 
 * 提供统一的错误处理和用户反馈机制
 * 包含错误提示显示、日志记录和错误分类处理
 * 
 * 需求: 16.1, 16.2, 16.3, 16.5, 16.6, 16.7, 16.8
 */
import { promptAction } from '@kit.ArkUI';

/**
 * ErrorHandler类
 * 
 * 提供应用级别的错误处理功能
 * 所有方法都是静态方法，可以在任何地方直接调用
 */
export class ErrorHandler {
  /**
   * Toast显示时长（毫秒）
   */
  private static readonly TOAST_DURATION: number = 2000;
  
  /**
   * Toast距离底部的距离（vp）
   */
  private static readonly TOAST_BOTTOM: number = 100;
  
  /**
   * 显示错误提示
   * 
   * 使用Toast组件向用户显示错误信息
   * 适用于需要用户感知的错误场景
   * 
   * @param message - 错误提示信息（中文）
   * 
   * @example
   * ErrorHandler.showError('卡片创建失败，请重试');
   * ErrorHandler.showError('图片大小不能超过5MB');
   */
  static showError(message: string): void {
    try {
      promptAction.showToast({
        message: message,
        duration: ErrorHandler.TOAST_DURATION,
        bottom: ErrorHandler.TOAST_BOTTOM
      });
    } catch (error) {
      // Toast显示失败时，降级到console输出
      console.error(`[ErrorHandler] Failed to show toast: ${message}`, error);
    }
  }
  
  /**
   * 记录错误日志
   * 
   * 使用console.error记录详细的错误信息和堆栈跟踪
   * 用于开发调试和问题排查
   * 
   * @param error - 错误对象
   * @param context - 错误发生的上下文（类名.方法名）
   * 
   * @example
   * try {
   *   // 某些操作
   * } catch (error) {
   *   ErrorHandler.logError(error as Error, 'CardRepository.updateCard');
   * }
   */
  static logError(error: Error, context: string): void {
    const timestamp = new Date().toISOString();
    const logMessage = `[${timestamp}] [${context}] ${error.message}`;
    
    // 记录错误信息
    console.error(logMessage);
    
    // 记录堆栈跟踪（如果存在）
    if (error.stack) {
      console.error(error.stack);
    }
  }
  
  /**
   * 处理验证错误
   * 
   * 用于表单验证场景，返回验证错误信息
   * 不显示Toast，由调用方决定如何展示错误
   * 
   * @param field - 字段名称（用于日志记录，当前未使用但保留用于未来扩展）
   * @param message - 验证错误信息
   * @returns 返回错误信息字符串
   * 
   * @example
   * const questionError = ErrorHandler.handleValidationError('question', '问题不能为空');
   * // 在ViewModel中设置错误状态
   * this.questionError = questionError;
   */
  static handleValidationError(field: string, message: string): string {
    // 验证错误是正常的用户行为，不需要记录日志
    // field参数保留用于未来可能的日志记录或错误追踪功能
    // 直接返回错误信息供ViewModel使用
    return message;
  }
  
  /**
   * 处理数据操作错误
   * 
   * 用于数据CRUD操作失败的场景
   * 记录详细日志并显示用户友好的错误提示
   * 
   * @param operation - 操作名称（如 'CardRepository.updateCard'）
   * @param error - 错误对象
   * 
   * @example
   * try {
   *   const success = CardRepository.updateCard(id, card);
   *   if (!success) {
   *     throw new Error('Card not found');
   *   }
   * } catch (error) {
   *   ErrorHandler.handleDataError('CardRepository.updateCard', error as Error);
   * }
   */
  static handleDataError(operation: string, error: Error): void {
    // 记录详细的错误日志
    ErrorHandler.logError(error, operation);
    
    // 显示用户友好的错误提示
    ErrorHandler.showError('操作失败，请重试');
  }
}
