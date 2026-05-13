# 云数据库 MVVM 架构实现

## 架构说明

按照标准的 MVVM 架构重新设计了云数据库集成方案：

```
┌─────────────────────────────────────────────────────────┐
│                    View Layer (UI)                       │
│              CloudDBTestPageNew.ets                      │
└─────────────────────┬───────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────┐
│                 ViewModel Layer                          │
│  ┌──────────────────────────────────────────────────┐  │
│  │  CloudServiceVM.ets                              │  │
│  │  - 云服务初始化                                    │  │
│  │  - 云认证逻辑                                      │  │
│  │  - 业务逻辑处理                                    │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────┬───────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────┐
│                Repository Layer                          │
│  ┌──────────────────────────────────────────────────┐  │
│  │  CardRepositoryNew.ets                           │  │
│  │  - 数据操作协调                                    │  │
│  │  - 本地缓存管理                                    │  │
│  │  - 模型转换                                        │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────┬───────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────┐
│                   Model Layer                            │
│  ┌──────────────────────────────────────────────────┐  │
│  │  CardModel.ets                                   │  │
│  │  - 云数据库 CRUD 操作                              │  │
│  │  - 数据查询                                        │  │
│  │  - 错误处理                                        │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────┬───────────────────────────────────┘
                      │
┌─────────────────────▼───────────────────────────────────┐
│                Data Client Layer                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │  MemoryCardCloud.ets                             │  │
│  │  - 云数据模型定义                                  │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

## 核心文件说明

### 1. CloudServiceVM.ets (ViewModel层)

**职责**：
- 云服务初始化
- 云认证逻辑
- 华为账号登录
- 业务逻辑处理

**关键方法**：
```typescript
class CloudServiceVM {
  // 初始化云服务
  async initCloudService(): Promise<boolean>
  
  // 云认证
  private async cloudAuth(): Promise<void>
  
  // 初始化云环境
  private async initCloudEnvironment(): Promise<void>
  
  // 静默登录
  async silentLogin(): Promise<string | undefined>
}

// 导出单例
export const cloudServiceVM = new CloudServiceVM();
```

**使用示例**：
```typescript
// 在页面或其他VM中初始化云服务
await cloudServiceVM.initCloudService();

// 获取用户openID
const openID = await cloudServiceVM.silentLogin();
```

### 2. CardModel.ets (Model层)

**职责**：
- 云数据库的基础 CRUD 操作
- 数据查询
- 错误处理和日志记录

**关键方法**：
```typescript
class CardModel {
  database = cloudDatabase.zone('default');
  
  // 查询所有卡片
  async queryAllCards(): Promise<MemoryCardCloud[]>
  
  // 根据ID查询卡片
  async queryCardById(id: string): Promise<MemoryCardCloud | undefined>
  
  // 插入或更新卡片
  async insertOrUpdateCard(card: MemoryCardCloud): Promise<boolean>
  
  // 删除卡片
  async deleteCard(card: MemoryCardCloud): Promise<boolean>
  
  // 根据状态查询卡片
  async queryCardsByStatus(status: number): Promise<MemoryCardCloud[]>
}

// 导出单例
export const cardModel = new CardModel();
```

**使用示例**：
```typescript
// 查询所有卡片
const cloudCards = await cardModel.queryAllCards();

// 插入卡片
const cloudCard = new MemoryCardCloud();
await cardModel.insertOrUpdateCard(cloudCard);
```

### 3. CardRepositoryNew.ets (Repository层)

**职责**：
- 协调云端和本地数据操作
- 管理本地缓存
- 模型转换（云端模型 ↔ 本地模型）
- 降级处理

**关键方法**：
```typescript
class CardRepositoryNew {
  private cards: MemoryCard[] = [];
  private isCloudInitialized: boolean = false;
  
  // 初始化云服务
  async initCloud(): Promise<void>
  
  // 添加卡片
  async addCard(card: MemoryCard): Promise<string>
  
  // 获取所有卡片
  async getAllCards(): Promise<MemoryCard[]>
  
  // 根据ID获取卡片
  async getCardById(id: string): Promise<MemoryCard | null>
  
  // 更新卡片
  async updateCard(id: string, card: MemoryCard): Promise<boolean>
  
  // 删除卡片
  async deleteCard(id: string): Promise<boolean>
  
  // 根据状态筛选
  async getCardsByStatus(status: ReviewStatus): Promise<MemoryCard[]>
  
  // 模型转换
  private convertCloudToLocal(cloudCards: MemoryCardCloud[]): MemoryCard[]
  private convertLocalToCloud(card: MemoryCard): MemoryCardCloud
}

// 导出单例
export const cardRepositoryNew = new CardRepositoryNew();
```

**使用示例**：
```typescript
// 获取所有卡片
const cards = await cardRepositoryNew.getAllCards();

// 创建新卡片
const card = new MemoryCard('问题', '答案', '');
await cardRepositoryNew.addCard(card);
```

### 4. CloudDBTestPageNew.ets (View层)

**职责**：
- UI 展示
- 用户交互
- 调用 Repository 层方法

**使用示例**：
```typescript
@Entry
@ComponentV2
struct CloudDBTestPageNew {
  @Local cards: MemoryCard[] = [];
  @Local isLoading: boolean = false;
  
  async getAllCards(): Promise<void> {
    this.isLoading = true;
    this.cards = await cardRepositoryNew.getAllCards();
    this.isLoading = false;
  }
}
```

## 关键改进

### 1. 移除静态方法

**之前（错误）**：
```typescript
class CardRepository {
  private static cards: MemoryCard[] = [];
  
  static async getAllCards(): Promise<MemoryCard[]> {
    // 错误：静态方法中使用 this
    this.cards = await CloudCardRepository.getAllCards();
    return this.cards;
  }
}
```

**现在（正确）**：
```typescript
class CardRepositoryNew {
  private cards: MemoryCard[] = [];
  
  async getAllCards(): Promise<MemoryCard[]> {
    // 正确：实例方法中使用 this
    this.cards = await cardModel.queryAllCards();
    return this.cards;
  }
}

// 导出单例供全局使用
export const cardRepositoryNew = new CardRepositoryNew();
```

### 2. 移除 throw err

**之前（错误）**：
```typescript
try {
  await cloudOperation();
} catch (err) {
  hilog.error(TAG, 'Error: %{public}s', JSON.stringify(err));
  throw err; // 错误：不应该 throw
}
```

**现在（正确）**：
```typescript
try {
  await cloudOperation();
  return true;
} catch (err) {
  hilog.error(TAG, 'Error: %{public}s', JSON.stringify(err));
  return false; // 正确：返回失败状态
}
```

### 3. 云服务初始化放在 VM 层

**之前**：在 EntryAbility 中初始化

**现在**：在 CloudServiceVM 中初始化

```typescript
// CloudServiceVM.ets
class CloudServiceVM {
  async initCloudService(): Promise<boolean> {
    // 云认证
    await this.cloudAuth();
    // 云环境初始化
    await this.initCloudEnvironment();
    return true;
  }
}
```

### 4. 单例模式

所有核心类都使用单例模式：

```typescript
// CloudServiceVM.ets
export const cloudServiceVM = new CloudServiceVM();

// CardModel.ets
export const cardModel = new CardModel();

// CardRepositoryNew.ets
export const cardRepositoryNew = new CardRepositoryNew();
```

## 使用流程

### 1. 初始化云服务

在页面的 `aboutToAppear` 或第一次使用时：

```typescript
@Entry
@ComponentV2
struct MyPage {
  async aboutToAppear() {
    // Repository 会自动初始化云服务
    await cardRepositoryNew.getAllCards();
  }
}
```

### 2. 查询数据

```typescript
// 查询所有卡片
const cards = await cardRepositoryNew.getAllCards();

// 根据ID查询
const card = await cardRepositoryNew.getCardById('card_123');

// 根据状态筛选
const needsReview = await cardRepositoryNew.getCardsByStatus(ReviewStatus.NEEDS_REVIEW);
```

### 3. 创建数据

```typescript
const card = new MemoryCard('问题', '答案', '');
const cardId = await cardRepositoryNew.addCard(card);
```

### 4. 更新数据

```typescript
const card = await cardRepositoryNew.getCardById('card_123');
if (card) {
  card.update('新问题', '新答案', '');
  await cardRepositoryNew.updateCard('card_123', card);
}
```

### 5. 删除数据

```typescript
await cardRepositoryNew.deleteCard('card_123');
```

## 测试步骤

### 1. 修改启动页面

在 `EntryAbility.ets` 中：

```typescript
windowStage.loadContent('pages/CloudDBTestPageNew', (err) => {
  // ...
});
```

### 2. 运行应用

- 连接华为真机
- 确保手机已登录华为账号
- 运行应用

### 3. 测试功能

1. 点击"查询所有卡片" - 测试查询功能
2. 点击"创建测试卡片" - 测试创建功能
3. 点击"更新第一张卡片" - 测试更新功能
4. 点击"删除第一张卡片" - 测试删除功能
5. 点击"查询需要复习的卡片" - 测试筛选功能

### 4. 查看日志

在 DevEco Studio 的 Log 窗口中搜索：

- `CloudServiceVM` - 云服务初始化日志
- `CardModel` - 数据库操作日志
- `CardRepositoryNew` - 仓库操作日志
- `CloudDBTestPageNew` - 页面操作日志

## 与旧版本的对比

| 特性 | 旧版本 | 新版本 (MVVM) |
|------|--------|---------------|
| 架构 | 静态方法 | MVVM 单例模式 |
| 云服务初始化 | EntryAbility | CloudServiceVM |
| 数据操作 | CloudCardRepository | CardModel |
| 业务逻辑 | CardRepository | CardRepositoryNew |
| 错误处理 | throw err | 返回 boolean |
| 静态方法 | 使用 this (错误) | 实例方法 (正确) |

## 优势

1. **符合 MVVM 架构**：职责清晰，易于维护
2. **单例模式**：全局唯一实例，避免重复初始化
3. **实例方法**：可以正确使用 this
4. **错误处理**：返回状态而不是抛出异常
5. **分层清晰**：VM、Model、Repository 各司其职
6. **易于测试**：每一层都可以独立测试
7. **易于扩展**：添加新功能只需在对应层添加方法

## 注意事项

1. **必须使用真机**：云服务不支持模拟器
2. **必须手动签名**：自动签名不支持云服务
3. **需要网络连接**：云数据库需要访问华为云
4. **需要华为账号**：设备必须登录华为账号

## 下一步

1. 将现有的 ViewModel 更新为使用 `cardRepositoryNew`
2. 在实际页面中集成新的架构
3. 测试所有功能确保正常工作
4. 移除旧版本的文件（可选）

## 参考示例

参考你提供的代码示例：

- `TabsIndexVM` - 云服务初始化和认证
- `AnwserModel` - Model 层数据操作
- `CategoryVM` - ViewModel 层业务逻辑

新的架构完全遵循了这些示例的设计模式。
