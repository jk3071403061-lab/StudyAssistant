/**
 * 卡片数据模型层
 * 
 * 负责云数据库的CRUD操作
 * 按照MVVM架构，Model层只负责数据操作，不包含业务逻辑
 */
import { cloudDatabase } from '@kit.CloudFoundationKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MemoryCardCloud } from './MemoryCardCloud';

const TAG = '[CardModel]';
const HILOG_DOMAIN = 0x0000;

/**
 * CardModel类
 * 
 * 提供云数据库的基础操作方法
 */
class CardModel {
  /**
   * 查询所有卡片
   * 
   * @returns 云端卡片数组
   */
  async queryAllCards(): Promise<MemoryCardCloud[]> {
    try {
      const query = new cloudDatabase.DatabaseQuery(MemoryCardCloud);
      query.orderByDesc('createdAt');
      
      const database = cloudDatabase.zone('default');
      const resultArray = await database.query(query);
      hilog.info(HILOG_DOMAIN, TAG, 'Query all cards success, count: %{public}d', resultArray?.length || 0);
      
      return resultArray as MemoryCardCloud[];
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Query all cards failed: %{public}s', JSON.stringify(err));
      return [];
    }
  }
  
  /**
   * 根据ID查询卡片
   * 
   * @param id - 卡片ID
   * @returns 云端卡片对象或undefined
   */
  async queryCardById(id: string): Promise<MemoryCardCloud | undefined> {
    try {
      const query = new cloudDatabase.DatabaseQuery(MemoryCardCloud);
      query.equalTo('id', id);
      
      const database = cloudDatabase.zone('default');
      const resultArray = await database.query(query);
      
      if (resultArray && resultArray.length > 0) {
        hilog.info(HILOG_DOMAIN, TAG, 'Query card by id success: %{public}s', id);
        return resultArray[0] as MemoryCardCloud;
      }
      
      hilog.info(HILOG_DOMAIN, TAG, 'Card not found: %{public}s', id);
      return undefined;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Query card by id failed: %{public}s', JSON.stringify(err));
      return undefined;
    }
  }
  
  /**
   * 插入或更新卡片
   * 
   * @param card - 云端卡片对象
   * @returns 操作是否成功
   */
  async insertOrUpdateCard(card: MemoryCardCloud): Promise<boolean> {
    try {
      const database = cloudDatabase.zone('default');
      await database.upsert(card);
      hilog.info(HILOG_DOMAIN, TAG, 'Upsert card success: %{public}s', card.id);
      return true;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Upsert card failed: %{public}s', JSON.stringify(err));
      return false;
    }
  }
  
  /**
   * 删除卡片
   * 
   * @param card - 云端卡片对象
   * @returns 操作是否成功
   */
  async deleteCard(card: MemoryCardCloud): Promise<boolean> {
    try {
      const database = cloudDatabase.zone('default');
      await database.delete(card);
      hilog.info(HILOG_DOMAIN, TAG, 'Delete card success: %{public}s', card.id);
      return true;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Delete card failed: %{public}s', JSON.stringify(err));
      return false;
    }
  }
  
  /**
   * 根据复习状态查询卡片
   * 
   * @param status - 复习状态
   * @returns 云端卡片数组
   */
  async queryCardsByStatus(status: number): Promise<MemoryCardCloud[]> {
    try {
      const query = new cloudDatabase.DatabaseQuery(MemoryCardCloud);
      query.equalTo('reviewStatus', status);
      query.orderByDesc('createdAt');
      
      const database = cloudDatabase.zone('default');
      const resultArray = await database.query(query);
      hilog.info(HILOG_DOMAIN, TAG, 'Query cards by status success, count: %{public}d', resultArray?.length || 0);
      
      return resultArray as MemoryCardCloud[];
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Query cards by status failed: %{public}s', JSON.stringify(err));
      return [];
    }
  }
}

/**
 * 导出CardModel单例
 */
export const cardModel = new CardModel();
