/**
 * 云数据库 MemoryCard 模型
 * 
 * 此类用于与云数据库交互
 * 根据文档标准生成
 */
import { cloudDatabase } from '@kit.CloudFoundationKit';

/**
 * MemoryCard 云数据库对象
 * 
 * 对应云端的 MemoryCard 对象类型
 */
export class MemoryCardCloud extends cloudDatabase.DatabaseObject {
  /**
   * 唯一标识符（主键）
   */
  id: string = '';
  
  /**
   * 问题文本
   */
  question: string = '';
  
  /**
   * 答案文本
   */
  answer: string = '';
  
  /**
   * 图片URI
   */
  imageUri: string = '';
  
  /**
   * 复习状态
   * 0: NEEDS_REVIEW (需要复习)
   * 1: MASTERED (已掌握)
   */
  reviewStatus: number = 0;
  
  /**
   * 创建时间戳（毫秒）
   */
  createdAt: number = 0;
  
  /**
   * 最后修改时间戳（毫秒）
   */
  updatedAt: number = 0;
  
  /**
   * 最后复习时间戳（毫秒）
   */
  lastReviewedAt: number = 0;
  
  /**
   * 构造函数
   */
  constructor() {
    super();
  }
  
  /**
   * 获取对象类型名称
   */
  getObjectTypeName(): string {
    return 'MemoryCard';
  }

  naturalbase_ClassName(): string {
    return 'MemoryCard';
  }
}
