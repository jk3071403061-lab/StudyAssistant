/**
 * 卡片仓库（新版本）
 * 
 * 提供记忆卡片的CRUD操作接口
 * 集成云数据库功能，支持本地和云端数据同步
 * 使用实例方法而非静态方法
 * 
 * 需求: 1.5, 2.1, 3.1, 4.9, 5.3, 6.3, 6.4, 7.1, 7.2, 7.3, 7.4, 7.5, 7.6, 7.7, 7.8
 */
import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';
import { MemoryCardCloud } from '../models/MemoryCardCloud';
import { cardModel } from '../models/CardModel';
import { cloudServiceVM } from '../viewmodels/CloudServiceVM';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = '[CardRepositoryNew]';
const HILOG_DOMAIN = 0x0000;

/**
 * CardRepositoryNew类
 * 
 * 提供卡片数据的增删改查操作
 * 优先使用云数据库，本地数组作为缓存
 */
class CardRepositoryNew {
  /**
   * 本地卡片缓存
   */
  private cards: MemoryCard[] = [];
  
  /**
   * 云服务是否已初始化
   */
  private isCloudInitialized: boolean = false;
  
  /**
   * 初始化云服务
   */
  async initCloud(): Promise<void> {
    if (!this.isCloudInitialized) {
      this.isCloudInitialized = await cloudServiceVM.initCloudService();
      if (this.isCloudInitialized) {
        hilog.info(HILOG_DOMAIN, TAG, 'Cloud service initialized');
      } else {
        hilog.error(HILOG_DOMAIN, TAG, 'Cloud service initialization failed');
      }
    }
  }
  
  /**
   * 添加新卡片
   * 
   * @param card - 要添加的记忆卡片对象
   * @returns 返回卡片的唯一标识符
   */
  async addCard(card: MemoryCard): Promise<string> {
    try {
      // 确保云服务已初始化
      await this.initCloud();
      
      // 转换为云端模型
      const cloudCard = this.convertLocalToCloud(card);
      
      // 添加到云端
      if (this.isCloudInitialized) {
        const saved = await cardModel.insertOrUpdateCard(cloudCard);
        if (!saved) {
          throw new Error(`Failed to upsert card to cloud: ${card.id}`);
        }
        hilog.info(HILOG_DOMAIN, TAG, 'Card added to cloud: %{public}s', card.id);
      }
      
      // 添加到本地缓存
      this.cards.push(card);
      
      return card.id;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to add card: %{public}s', JSON.stringify(err));
      // 即使云端失败，也添加到本地
      this.cards.push(card);
      return card.id;
    }
  }
  
  /**
   * 获取所有卡片
   * 
   * @returns 所有卡片的数组
   */
  async getAllCards(): Promise<MemoryCard[]> {
    try {
      // 确保云服务已初始化
      await this.initCloud();
      
      // 从云端获取数据
      if (this.isCloudInitialized) {
        const cloudCards = await cardModel.queryAllCards();
        this.cards = this.convertCloudToLocal(cloudCards);
        hilog.info(HILOG_DOMAIN, TAG, 'Loaded %{public}d cards from cloud', this.cards.length);
      }
      
      return this.cards;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to get cards from cloud: %{public}s', JSON.stringify(err));
      // 云端失败时返回本地缓存
      return this.cards;
    }
  }
  
  /**
   * 根据ID获取单个卡片
   * 
   * @param id - 卡片的唯一标识符
   * @returns 找到的卡片对象，如果不存在则返回null
   */
  async getCardById(id: string): Promise<MemoryCard | null> {
    try {
      // 确保云服务已初始化
      await this.initCloud();
      
      // 从云端获取
      if (this.isCloudInitialized) {
        const cloudCard = await cardModel.queryCardById(id);
        if (cloudCard) {
          const cards = this.convertCloudToLocal([cloudCard]);
          const index = this.cards.findIndex(c => c.id === id);
          if (index === -1) {
            this.cards.push(cards[0]);
          } else {
            this.cards[index] = cards[0];
          }
          return cards[0];
        }
      }
      
      // 云端未找到，从本地缓存查找
      const card = this.cards.find(c => c.id === id);
      return card || null;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to get card by id: %{public}s', JSON.stringify(err));
      // 失败时从本地缓存查找
      const card = this.cards.find(c => c.id === id);
      return card || null;
    }
  }
  
  /**
   * 更新卡片
   * 
   * @param id - 要更新的卡片ID
   * @param card - 包含新数据的卡片对象
   * @returns 更新成功返回true，失败返回false
   */
  async updateCard(id: string, card: MemoryCard): Promise<boolean> {
    try {
      // 确保云服务已初始化
      await this.initCloud();
      
      // 转换为云端模型
      const cloudCard = this.convertLocalToCloud(card);
      
      // 更新云端
      if (this.isCloudInitialized) {
        const saved = await cardModel.insertOrUpdateCard(cloudCard);
        if (!saved) {
          throw new Error(`Failed to upsert card to cloud: ${card.id}`);
        }
        hilog.info(HILOG_DOMAIN, TAG, 'Card updated in cloud: %{public}s', card.id);
      }
      
      // 更新本地缓存
      const index = this.cards.findIndex(c => c.id === id);
      if (index === -1) {
        this.cards.push(card);
      } else {
        this.cards[index] = card;
      }
      
      return true;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to update card: %{public}s', JSON.stringify(err));
      // 即使云端失败，也更新本地
      const index = this.cards.findIndex(c => c.id === id);
      if (index === -1) {
        this.cards.push(card);
      } else {
        this.cards[index] = card;
      }
      return true;
    }
  }
  
  /**
   * 删除卡片
   * 
   * @param id - 要删除的卡片ID
   * @returns 删除成功返回true，失败返回false
   */
  async deleteCard(id: string): Promise<boolean> {
    try {
      // 确保云服务已初始化
      await this.initCloud();
      
      // 从本地缓存查找卡片，缓存未命中时再从云端查一次
      let index = this.cards.findIndex(c => c.id === id);
      let card: MemoryCard | null = index === -1 ? await this.getCardById(id) : this.cards[index];
      if (!card) {
        return false;
      }
      
      // 转换为云端模型
      const cloudCard = this.convertLocalToCloud(card);
      
      // 从云端删除
      if (this.isCloudInitialized) {
        const deleted = await cardModel.deleteCard(cloudCard);
        if (!deleted) {
          throw new Error(`Failed to delete card from cloud: ${card.id}`);
        }
        hilog.info(HILOG_DOMAIN, TAG, 'Card deleted from cloud: %{public}s', card.id);
      }
      
      // 从本地缓存删除
      index = this.cards.findIndex(c => c.id === id);
      if (index !== -1) {
        this.cards.splice(index, 1);
      }
      
      return true;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to delete card: %{public}s', JSON.stringify(err));
      // 即使云端失败，也从本地删除
      const index = this.cards.findIndex(c => c.id === id);
      if (index === -1) {
        return false;
      }
      this.cards.splice(index, 1);
      return true;
    }
  }
  
  /**
   * 根据复习状态筛选卡片
   * 
   * @param status - 复习状态（NEEDS_REVIEW 或 MASTERED）
   * @returns 符合条件的卡片数组
   */
  async getCardsByStatus(status: ReviewStatus): Promise<MemoryCard[]> {
    try {
      await this.initCloud();
      
      if (this.isCloudInitialized) {
        const statusNumber = this.reviewStatusToNumber(status);
        const cloudCards = await cardModel.queryCardsByStatus(statusNumber);
        const cards = this.convertCloudToLocal(cloudCards);
        hilog.info(HILOG_DOMAIN, TAG, 'Loaded %{public}d cards with status %{public}d from cloud', cards.length, statusNumber);
        return cards;
      }
      
      return this.cards.filter(card => card.reviewStatus === status);
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to get cards by status: %{public}s', JSON.stringify(err));
      return this.cards.filter(card => card.reviewStatus === status);
    }
  }
  
  /**
   * 清空所有卡片
   * 
   * 清空本地缓存（不影响云端数据）
   */
  clearAll(): void {
    this.cards = [];
    hilog.info(HILOG_DOMAIN, TAG, 'Local cache cleared');
  }
  
  private convertCloudToLocal(cloudCards: MemoryCardCloud[]): MemoryCard[] {
    if (!cloudCards || cloudCards.length === 0) {
      return [];
    }
    
    return cloudCards.map(cloudCard => {
      const card = new MemoryCard(
        cloudCard.question,
        cloudCard.answer,
        cloudCard.imageUri
      );
      
      card.id = cloudCard.id;
      card.reviewStatus = this.numberToReviewStatus(cloudCard.reviewStatus);
      card.createdAt = cloudCard.createdAt;
      card.updatedAt = cloudCard.updatedAt;
      card.lastReviewedAt = cloudCard.lastReviewedAt;
      
      return card;
    });
  }
  
  private convertLocalToCloud(card: MemoryCard): MemoryCardCloud {
    const cloudCard = new MemoryCardCloud();
    
    cloudCard.id = card.id;
    cloudCard.question = card.question;
    cloudCard.answer = card.answer;
    cloudCard.imageUri = card.imageUri;
    cloudCard.reviewStatus = this.reviewStatusToNumber(card.reviewStatus);
    cloudCard.createdAt = card.createdAt;
    cloudCard.updatedAt = card.updatedAt;
    cloudCard.lastReviewedAt = card.lastReviewedAt;
    
    return cloudCard;
  }

  /**
   * 将数字转换为复习状态枚举
   *
   * @param status - 数字状态（0: NEEDS_REVIEW, 1: MASTERED）
   * @returns 复习状态枚举
   */
  private numberToReviewStatus(status: number): ReviewStatus {
    switch (status) {
      case 0:
        return ReviewStatus.NEEDS_REVIEW;
      case 1:
        return ReviewStatus.MASTERED;
      default:
        return ReviewStatus.NEEDS_REVIEW;
    }
  }

  /**
   * 将复习状态枚举转换为数字
   *
   * @param status - 复习状态枚举
   * @returns 数字状态（0: NEEDS_REVIEW, 1: MASTERED）
   */
  private reviewStatusToNumber(status: ReviewStatus): number {
    switch (status) {
      case ReviewStatus.NEEDS_REVIEW:
        return 0;
      case ReviewStatus.MASTERED:
        return 1;
      default:
        return 0;
    }
  }
}

/**
 * 导出CardRepositoryNew单例
 */
export const cardRepositoryNew = new CardRepositoryNew();
