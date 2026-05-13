/**
 * AI对话消息类型枚举
 * 
 * 用途：
 * - 区分AI对话中的用户消息和AI响应消息
 * - 用于消息列表的渲染和样式区分
 * 
 * 使用场景：
 * - 在AIMessage数据模型中标识消息来源
 * - 在AITutorPage中根据类型渲染不同样式的消息气泡
 */
enum MessageType {
  /**
   * 用户发送的消息
   * - 显示在对话界面右侧
   * - 使用用户主题色背景
   */
  USER = 'USER',
  
  /**
   * AI助手的响应消息
   * - 显示在对话界面左侧
   * - 使用AI主题色背景
   * - 可能包含建议创建记忆卡片的操作
   */
  AI = 'AI'
}

export default MessageType;
