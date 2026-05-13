/**
 * 卡片验证工具类
 * 提供记忆卡片数据的验证方法
 * 
 * 验证规则:
 * - 问题文本: 非空，最大长度500字符
 * - 答案文本: 非空，最大长度2000字符
 * - 图片URI: 可选，格式验证
 * 
 * 需求: 1.2, 1.3, 4.8, 11.6, 11.7
 */
export class CardValidation {
  /**
   * 问题文本最大长度限制
   */
  private static readonly MAX_QUESTION_LENGTH: number = 500;

  /**
   * 答案文本最大长度限制
   */
  private static readonly MAX_ANSWER_LENGTH: number = 2000;

  /**
   * 验证问题文本
   * 
   * @param question - 待验证的问题文本
   * @returns 错误信息字符串，如果验证通过则返回空字符串
   * 
   * @example
   * const error1 = CardValidation.validateQuestion(''); // "问题不能为空"
   * const error2 = CardValidation.validateQuestion('有效问题'); // ""
   * const error3 = CardValidation.validateQuestion('a'.repeat(501)); // "问题文本不能超过500个字符"
   */
  static validateQuestion(question: string): string {
    // 验证非空（包括空白字符）
    if (!question || question.trim().length === 0) {
      return '问题不能为空';
    }

    // 验证长度限制
    if (question.trim().length > CardValidation.MAX_QUESTION_LENGTH) {
      return '问题文本不能超过500个字符';
    }

    return '';
  }

  /**
   * 验证答案文本
   * 
   * @param answer - 待验证的答案文本
   * @returns 错误信息字符串，如果验证通过则返回空字符串
   * 
   * @example
   * const error1 = CardValidation.validateAnswer(''); // "答案不能为空"
   * const error2 = CardValidation.validateAnswer('有效答案'); // ""
   * const error3 = CardValidation.validateAnswer('a'.repeat(2001)); // "答案文本不能超过2000个字符"
   */
  static validateAnswer(answer: string): string {
    // 验证非空（包括空白字符）
    if (!answer || answer.trim().length === 0) {
      return '答案不能为空';
    }

    // 验证长度限制
    if (answer.trim().length > CardValidation.MAX_ANSWER_LENGTH) {
      return '答案文本不能超过2000个字符';
    }

    return '';
  }

  /**
   * 验证图片URI
   * 
   * @param uri - 待验证的图片URI
   * @returns 错误信息字符串，如果验证通过则返回空字符串
   * 
   * @remarks
   * 图片是可选的，空URI被视为有效
   * 当前实现仅检查URI是否为空，未来可扩展格式验证
   * 
   * @example
   * const error1 = CardValidation.validateImageUri(''); // ""
   * const error2 = CardValidation.validateImageUri('file://path/to/image.png'); // ""
   */
  static validateImageUri(uri: string): string {
    // 图片是可选的，空URI是有效的
    if (uri.length === 0) {
      return '';
    }

    // 未来可以在这里添加URI格式验证
    // 例如: 检查是否以 file:// 或 resource:// 开头
    // 当前实现接受任何非空URI

    return '';
  }
}
