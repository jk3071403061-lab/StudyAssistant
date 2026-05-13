/**
 * 卡片列表页面
 * 
 * 功能说明：
 * - 显示所有记忆卡片的列表
 * - 支持点击卡片查看详情
 * - 提供创建新卡片的入口
 * - 显示卡片的问题、创建时间、复习状态和图片缩略图
 * - 空状态提示
 * 
 * 需求: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 2.7, 8.7, 8.8, 8.9, 9.3, 9.4, 15.6
 */

import { CardListViewModel } from '../viewmodels/CardListViewModel';
import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';

/**
 * 卡片列表页面控制器
 * 用于外部控制页面刷新
 */
export class CardListPageController {
  private refreshCallback: (() => void) | null = null;
  
  /**
   * 设置刷新回调
   */
  setRefreshCallback(callback: () => void): void {
    this.refreshCallback = callback;
  }
  
  /**
   * 触发刷新
   */
  refresh(): void {
    if (this.refreshCallback) {
      this.refreshCallback();
    }
  }
}

/**
 * 卡片列表页面组件
 * 
 * 使用@Local装饰器管理CardListViewModel实例
 */
@Builder
export function CardListPageBuilder(controller?: CardListPageController) {
  CardListPage({ controller: controller });
}
@Entry
@ComponentV2
struct CardListPage {
  /**
   * 控制器（可选）
   */
  @Param @Require controller?: CardListPageController;
  
  /**
   * 卡片列表视图模型
   * 使用@Local装饰器创建本地状态实例
   */
  @Local viewModel: CardListViewModel = new CardListViewModel();
  
  /**
   * 图片加载错误状态映射
   * 使用卡片ID作为key，记录哪些卡片的图片加载失败
   */
  @Local imageErrorMap: Map<string, boolean> = new Map();
  
  /**
   * 页面构建方法
   */
  build() {
    Column() {
      this.Header();

      if (this.viewModel.errorMessage.length > 0) {
        this.ErrorBanner();
      }

      // 卡片列表或空状态
      if (this.viewModel.isLoading) {
        this.LoadingState();
      } else if (this.viewModel.cards.length === 0) {
        // 空状态提示
        this.EmptyState();
      } else {
        // 卡片列表
        this.CardList();
      }
      
      // 创建按钮（悬浮按钮）
      this.CreateButton();
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  @Builder
  Header() {
    Row() {
      Column({ space: 4 }) {
        Text('记忆卡片')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#15171A')
        Text('把知识点拆成问题和答案')
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('新建')
        .height(34)
        .fontSize(13)
        .fontColor('#FFFFFF')
        .backgroundColor('#1F6FEB')
        .borderRadius(8)
        .onClick(() => {
          this.viewModel.navigateToCreate();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  ErrorBanner() {
    Text(this.viewModel.errorMessage)
      .width('100%')
      .padding(12)
      .fontSize(13)
      .fontColor('#B42318')
      .backgroundColor('#FFF4F2')
  }
  
  /**
   * 页面即将显示时的生命周期回调
   */
  aboutToAppear(): void {
    // 页面准备就绪时加载卡片
    this.viewModel.loadCards();
    
    // 注册刷新回调
    if (this.controller) {
      this.controller.setRefreshCallback(() => {
        this.refreshData();
      });
    }
  }
  
  /**
   * 公开方法：刷新数据
   * 供外部调用以刷新卡片列表
   */
  refreshData(): void {
    this.viewModel.loadCards();
  }
  
  /**
   * 页面显示时的生命周期回调
   */
  onReady(): void {
    // 页面准备就绪时加载卡片
    this.viewModel.loadCards();
  }
  
  /**
   * 标题栏组件
   */
  /**
   * 卡片列表组件
   */
  @Builder
  CardList() {
    List({ space: 12 }) {
      ForEach(this.viewModel.cards, (card: MemoryCard) => {
        ListItem() {
          this.CardListItem(card);
        }
        .onClick(() => {
          // 点击卡片，导航到详情页
          this.viewModel.navigateToDetail(card.id);
        })
      }, (card: MemoryCard) => card.id)
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .scrollBar(BarState.Auto)
  }
  
  /**
   * 卡片列表项组件
   * 
   * @param card - 记忆卡片数据
   */
  @Builder
  CardListItem(card: MemoryCard) {
    Row() {
      // 左侧：图片缩略图（如果有）
      if (card.hasImage()) {
        this.ThumbnailImage(card)
      }
      
      // 中间：卡片信息
      Column({ space: 8 }) {
        // 问题文本
        Text(card.question)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        
        // 底部信息行：创建时间和复习状态
        Row({ space: 12 }) {
          // 创建时间
          Text(this.formatDate(card.createdAt))
            .fontSize(12)
            .fontColor('#999999')
          
          // 复习状态标签
          Text(this.getStatusText(card.reviewStatus))
            .fontSize(12)
            .fontColor(this.getStatusColor(card.reviewStatus))
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor(this.getStatusBackgroundColor(card.reviewStatus))
            .borderRadius(4)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      
      // 右侧：箭头图标
      Text('›')
        .fontSize(24)
        .fontColor('#CCCCCC')
        .margin({ left: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .shadow({
      radius: 6,
      color: '#10000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  LoadingState() {
    Column({ space: 12 }) {
      LoadingProgress()
        .width(36)
        .height(36)
        .color('#1F6FEB')
      Text('正在同步卡片')
        .fontSize(14)
        .fontColor('#6B7280')
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }
  
  /**
   * 空状态组件
   */
  @Builder
  EmptyState() {
    Column({ space: 16 }) {
      // 空状态文字
      Text('还没有记忆卡片')
        .fontSize(18)
        .fontColor('#15171A')
        .fontWeight(FontWeight.Medium)
      
      Text('点击新建，或让小艺把知识点整理成卡片')
        .fontSize(14)
        .fontColor('#999999')
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }
  
  /**
   * 创建按钮组件（悬浮按钮）
   */
  @Builder
  CreateButton() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Button({ type: ButtonType.Circle }) {
        Text('+')
          .fontSize(32)
          .fontColor('#FFFFFF')
      }
      .width(56)
      .height(56)
      .backgroundColor('#1F6FEB')
      .shadow({
        radius: 12,
        color: '#301F6FEB',
        offsetX: 0,
        offsetY: 4
      })
      .onClick(() => {
        // 点击创建按钮，导航到创建页面
        this.viewModel.navigateToCreate();
      })
      .margin({ right: 16, bottom: 16 })
    }
    .width('100%')
    .height(88) // 按钮高度 + 边距
  }
  
  /**
   * 格式化日期时间戳
   * 
   * @param timestamp - 时间戳（毫秒）
   * @returns 格式化后的日期字符串
   */
  private formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }
  
  /**
   * 获取复习状态文本
   * 
   * @param status - 复习状态
   * @returns 状态文本
   */
  private getStatusText(status: ReviewStatus): string {
    switch (status) {
      case ReviewStatus.NEEDS_REVIEW:
        return '需复习';
      case ReviewStatus.MASTERED:
        return '已掌握';
      default:
        return '未知';
    }
  }
  
  /**
   * 获取复习状态文字颜色
   * 
   * @param status - 复习状态
   * @returns 颜色值
   */
  private getStatusColor(status: ReviewStatus): string {
    switch (status) {
      case ReviewStatus.NEEDS_REVIEW:
        return '#FF9500'; // 橙色
      case ReviewStatus.MASTERED:
        return '#34C759'; // 绿色
      default:
        return '#999999'; // 灰色
    }
  }
  
  /**
   * 获取复习状态背景颜色
   * 
   * @param status - 复习状态
   * @returns 背景颜色值
   */
  private getStatusBackgroundColor(status: ReviewStatus): string {
    switch (status) {
      case ReviewStatus.NEEDS_REVIEW:
        return '#FFF3E0'; // 浅橙色
      case ReviewStatus.MASTERED:
        return '#E8F5E9'; // 浅绿色
      default:
        return '#F5F5F5'; // 浅灰色
    }
  }
  
  /**
   * 缩略图组件（带错误处理）
   * 
   * @param card - 记忆卡片数据
   */
  @Builder
  ThumbnailImage(card: MemoryCard) {
    if (this.imageErrorMap.get(card.id)) {
      // 图片加载失败，显示占位图标
      Column() {
        Text('🖼️')
          .fontSize(32)
      }
      .width(60)
      .height(60)
      .borderRadius(8)
      .backgroundColor('#F0F0F0')
      .justifyContent(FlexAlign.Center)
      .margin({ right: 12 })
    } else {
      // 正常显示图片
      Image(card.imageUri)
        .width(60)
        .height(60)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .margin({ right: 12 })
        .onError(() => {
          // 图片加载失败时的回调
          this.imageErrorMap.set(card.id, true);
        })
    }
  }
}
