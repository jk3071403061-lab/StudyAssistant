/**
 * 卡片仓库
 * 
 * 提供记忆卡片的CRUD操作接口
 * 使用内存静态数组存储数据（用于前端测试）
 * 
 * 需求: 1.5, 2.1, 3.1, 4.9, 5.3, 6.3, 6.4, 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 7.8
 */
import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';

/**
 * CardRepository类
 * 
 * 提供卡片数据的增删改查操作
 * 所有方法都是静态方法，数据存储在静态数组中
 */
export class CardRepository {
  /**
   * 私有静态数组存储所有卡片
   * 应用重启后数据会丢失（内存存储）
   */
  private static cards: MemoryCard[] = [];
  
  /**
   * 添加新卡片
   * 
   * 将卡片添加到仓库中，并返回卡片的唯一ID
   * 
   * @param card - 要添加的记忆卡片对象
   * @returns 返回卡片的唯一标识符
   * 
   * @example
   * const card = new MemoryCard('问题', '答案');
   * const cardId = CardRepository.addCard(card);
   * console.log('卡片ID:', cardId);
   */
  static addCard(card: MemoryCard): string {
    CardRepository.cards.push(card);
    return card.id;
  }
  
  /**
   * 获取所有卡片
   * 
   * 返回仓库中的所有卡片数组
   * 
   * @returns 所有卡片的数组
   * 
   * @example
   * const allCards = CardRepository.getAllCards();
   * console.log('卡片总数:', allCards.length);
   */
  static getAllCards(): MemoryCard[] {
    return CardRepository.cards;
  }
  
  /**
   * 根据ID获取单个卡片
   * 
   * 通过卡片的唯一标识符查找并返回卡片
   * 
   * @param id - 卡片的唯一标识符
   * @returns 找到的卡片对象，如果不存在则返回null
   * 
   * @example
   * const card = CardRepository.getCardById('card_123');
   * if (card) {
   *   console.log('找到卡片:', card.question);
   * } else {
   *   console.log('卡片不存在');
   * }
   */
  static getCardById(id: string): MemoryCard | null {
    const card = CardRepository.cards.find(c => c.id === id);
    return card || null;
  }
  
  /**
   * 更新卡片
   * 
   * 根据ID查找卡片并更新其内容
   * 
   * @param id - 要更新的卡片ID
   * @param card - 包含新数据的卡片对象
   * @returns 更新成功返回true，失败返回false
   * 
   * @example
   * const card = CardRepository.getCardById('card_123');
   * if (card) {
   *   card.update('新问题', '新答案', '');
   *   const success = CardRepository.updateCard('card_123', card);
   *   console.log('更新结果:', success);
   * }
   */
  static updateCard(id: string, card: MemoryCard): boolean {
    const index = CardRepository.cards.findIndex(c => c.id === id);
    if (index === -1) {
      return false;
    }
    CardRepository.cards[index] = card;
    return true;
  }
  
  /**
   * 删除卡片
   * 
   * 根据ID从仓库中删除卡片
   * 
   * @param id - 要删除的卡片ID
   * @returns 删除成功返回true，失败返回false
   * 
   * @example
   * const success = CardRepository.deleteCard('card_123');
   * if (success) {
   *   console.log('卡片已删除');
   * } else {
   *   console.log('卡片不存在');
   * }
   */
  static deleteCard(id: string): boolean {
    const index = CardRepository.cards.findIndex(c => c.id === id);
    if (index === -1) {
      return false;
    }
    CardRepository.cards.splice(index, 1);
    return true;
  }
  
  /**
   * 根据复习状态筛选卡片
   * 
   * 返回指定复习状态的所有卡片
   * 
   * @param status - 复习状态（NEEDS_REVIEW 或 MASTERED）
   * @returns 符合条件的卡片数组
   * 
   * @example
   * // 获取所有需要复习的卡片
   * const needsReview = CardRepository.getCardsByStatus(ReviewStatus.NEEDS_REVIEW);
   * console.log('需要复习的卡片数:', needsReview.length);
   * 
   * // 获取所有已掌握的卡片
   * const mastered = CardRepository.getCardsByStatus(ReviewStatus.MASTERED);
   * console.log('已掌握的卡片数:', mastered.length);
   */
  static getCardsByStatus(status: ReviewStatus): MemoryCard[] {
    return CardRepository.cards.filter(card => card.reviewStatus === status);
  }
  
  /**
   * 清空所有卡片
   * 
   * 删除仓库中的所有卡片，主要用于测试场景
   * 
   * @example
   * CardRepository.clearAll();
   * console.log('所有卡片已清空');
   */
  static clearAll(): void {
    CardRepository.cards = [];
  }
}
