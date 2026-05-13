/**
 * 复习状态枚举
 * 
 * 用于表示记忆卡片的复习状态
 * - NEEDS_REVIEW: 需要复习
 * - MASTERED: 已掌握
 * 
 * 需求: 1.6, 6.3, 6.4
 */
enum ReviewStatus {
  /**
   * 需要复习
   * 表示该卡片尚未掌握，需要继续复习
   */
  NEEDS_REVIEW = 'NEEDS_REVIEW',
  
  /**
   * 已掌握
   * 表示该卡片已经掌握，不需要频繁复习
   */
  MASTERED = 'MASTERED'
}

export default ReviewStatus;
