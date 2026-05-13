# 鸿蒙AI学习助手 - MVVM架构说明

## 项目结构

本项目严格遵循MVVM（Model-View-ViewModel）架构模式，使用ArkTS语言和鸿蒙状态管理V2技术栈开发。

### 目录结构

```
ets/
├── models/              # Model层 - 数据模型
│   ├── MemoryCard.ets          # 记忆卡片数据模型
│   └── ReviewStatus.ets        # 复习状态枚举
│
├── data/                # Data层 - 数据存储
│   ├── CardRepository.ets      # 卡片仓库（内存存储）
│   └── ImageManager.ets        # 图片管理器
│
├── viewmodels/          # ViewModel层 - 业务逻辑
│   ├── CardListViewModel.ets   # 卡片列表视图模型
│   ├── CardDetailViewModel.ets # 卡片详情视图模型
│   ├── CardFormViewModel.ets   # 卡片表单视图模型
│   └── ReviewViewModel.ets     # 复习视图模型
│
├── pages/               # View层 - 页面组件
│   ├── CardListPage.ets        # 卡片列表页
│   ├── CardDetailPage.ets      # 卡片详情页
│   ├── CardCreatePage.ets      # 卡片创建页
│   └── CardEditPage.ets        # 卡片编辑页
│
├── views/               # View层 - 可复用UI组件
│   └── (可复用的UI组件)
│
├── infrastructure/      # Infrastructure层 - 基础设施
│   ├── NavigationManager.ets   # 导航管理器
│   ├── AnimationController.ets # 动画控制器
│   └── ErrorHandler.ets        # 错误处理器
│
├── utils/               # 工具类
│   ├── IdGenerator.ets         # ID生成器
│   └── CardValidation.ets      # 卡片验证工具
│
├── modules/             # 预留模块
│   ├── ai-tutor/               # AI私教模块（预留）
│   └── desktop-card/           # 桌面服务卡片模块（预留）
│
└── entryability/        # 应用入口
    └── EntryAbility.ets        # 应用启动入口
```

## MVVM架构分层说明

### Model层（models/）
**职责**：
- 定义数据实体结构
- 实现数据验证逻辑
- 提供数据转换方法
- 不包含UI逻辑和业务逻辑

**关键类**：
- `MemoryCard`：记忆卡片数据模型
- `ReviewStatus`：复习状态枚举

### Data层（data/）
**职责**：
- 数据存储和检索
- 数据持久化（本项目使用内存存储）
- 数据源管理

**关键类**：
- `CardRepository`：卡片数据仓库
- `ImageManager`：图片管理器

### ViewModel层（viewmodels/）
**职责**：
- 处理所有业务逻辑
- 管理可观察状态（使用@ObservedV2和@Trace）
- 协调Model层和Data层
- 响应View层的用户操作
- 不直接操作UI组件

**关键类**：
- `CardListViewModel`：管理卡片列表状态和操作
- `CardDetailViewModel`：管理卡片详情展示逻辑
- `CardFormViewModel`：管理卡片创建和编辑表单
- `ReviewViewModel`：管理复习流程和状态标记

### View层（pages/ 和 views/）
**职责**：
- 声明式UI组件定义
- 用户交互事件绑定
- 通过@Local和@Param与ViewModel通信
- 不包含业务逻辑
- 不直接访问Model层

**关键页面**：
- `CardListPage`：卡片列表展示页
- `CardDetailPage`：卡片详情和复习页
- `CardCreatePage`：卡片创建页
- `CardEditPage`：卡片编辑页

### Infrastructure层（infrastructure/）
**职责**：
- 提供基础设施服务
- 导航管理
- 动画控制
- 错误处理

**关键类**：
- `NavigationManager`：导航管理器
- `AnimationController`：动画控制器
- `ErrorHandler`：错误处理器

## 技术栈

- **开发语言**：ArkTS（TypeScript的鸿蒙增强超集）
- **架构模式**：MVVM（Model-View-ViewModel）
- **状态管理**：状态管理V2（@ObservedV2、@Trace、@Local、@Param）
- **路由方案**：Navigation组件
- **动画系统**：鸿蒙显式动画API（animateTo）
- **数据存储**：内存静态数组（用于前端测试）

## 代码规范

### 命名规范
- **类名和枚举名**：大驼峰命名法（PascalCase）
  - 示例：`MemoryCard`, `ReviewStatus`, `CardListViewModel`
- **变量名和方法名**：小驼峰命名法（camelCase）
  - 示例：`questionText`, `loadCards()`, `navigateToDetail()`
- **常量名**：全大写加下划线（UPPER_SNAKE_CASE）
  - 示例：`MAX_IMAGE_SIZE`, `ANIMATION_DURATION`

### 类型安全
- **禁止使用**：`any`、`undefined`类型
- **必须明确类型**：所有变量和函数返回值必须有明确的类型声明

### 状态管理V2装饰器
- **必须使用**：
  - `@ObservedV2`：标记可观察的类
  - `@Trace`：标记需要追踪的属性
  - `@Local`：管理组件本地状态
  - `@Param`：接收父组件参数
- **禁止使用**：旧版装饰器（`@State`、`@Link`、`@Prop`）

### 变量声明
- **使用 `const`**：声明不可变变量
- **使用 `let`**：声明可变变量
- **禁止使用 `var`**

## 数据流向

```
用户操作 → View层 → ViewModel层 → Model层/Data层
                ↓
            状态更新
                ↓
            UI自动刷新
```

## 预留模块说明

### AI私教模块（modules/ai-tutor/）
为未来AI对话辅导功能预留的模块，将提供：
- AI对话交互
- 学习辅导建议
- 与记忆卡片系统集成

### 桌面服务卡片模块（modules/desktop-card/）
为未来桌面小组件功能预留的模块，将提供：
- 桌面卡片展示
- 待复习卡片数量显示
- 快速跳转到应用

## 开发指南

### 添加新功能
1. 在Model层定义数据模型
2. 在Data层实现数据存储逻辑
3. 在ViewModel层实现业务逻辑
4. 在View层实现UI组件
5. 在Infrastructure层添加必要的基础服务

### 状态管理示例

```typescript
// ViewModel
@ObservedV2
class CardListViewModel {
  @Trace cards: MemoryCard[] = [];
  
  loadCards(): void {
    this.cards = CardRepository.getAllCards();
  }
}

// View
@Component
struct CardListPage {
  @Local viewModel: CardListViewModel = new CardListViewModel();
  
  build() {
    List() {
      ForEach(this.viewModel.cards, (card: MemoryCard) => {
        ListItem() {
          Text(card.question)
        }
      })
    }
  }
}
```

### 导航示例

```typescript
// 导航到详情页
NavigationManager.navigateToCardDetail(cardId);

// 返回上一页
NavigationManager.goBack();
```

## 测试策略

- **单元测试**：测试Model层和ViewModel层的业务逻辑
- **快照测试**：验证UI组件的渲染输出
- **集成测试**：验证多个组件协作的完整流程

## 参考文档

- [HarmonyOS NEXT开发文档](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/application-dev-guide-V5)
- [ArkTS语言规范](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-get-started-V5)
- [状态管理V2](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-new-observedV2-and-trace-V5)
- [Navigation组件](https://developer.huawei.com/consumer/cn/doc/harmonyos-references-V5/ts-basic-components-navigation-V5)
