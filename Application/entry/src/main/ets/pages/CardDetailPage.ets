/**
 * 卡片详情页面
 * 
 * 功能说明：
 * - 显示记忆卡片的完整信息（问题、答案、图片）
 * - 实现卡片翻转动画效果（问题面 ↔ 答案面）
 * - 提供复习状态标记功能（会了/还需复习）
 * - 提供编辑和删除卡片的操作入口
 * 
 * 需求: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6, 3.7, 3.8, 3.9, 6.1, 6.2, 6.3, 6.4, 6.6, 8.7, 8.8, 8.9, 9.3, 9.4, 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7, 14.8, 15.7
 */

import { CardDetailViewModel } from '../viewmodels/CardDetailViewModel';
import { ReviewViewModel } from '../viewmodels/ReviewViewModel';
import { NavigationManager } from '../infrastructure/NavigationManager';

/**
 * 卡片详情页面构建器
 * 
 * 用于在Navigation的navDestinationBuilder中注册页面
 */
@Builder
export function CardDetailPageBuilder() {
  CardDetailPage();
}

/**
 * 卡片详情页面组件
 * 
 * 使用NavDestination作为Navigation容器中的页面
 * 使用@Local装饰器管理CardDetailViewModel和ReviewViewModel实例
 * 使用@Param装饰器接收cardId导航参数
 */
@Entry
@ComponentV2
struct CardDetailPage {
  /**
   * 卡片详情视图模型
   * 使用@Local装饰器创建本地状态实例
   */
  @Local cardDetailViewModel: CardDetailViewModel = new CardDetailViewModel();
  
  /**
   * 复习视图模型
   * 使用@Local装饰器创建本地状态实例
   */
  @Local reviewViewModel: ReviewViewModel = new ReviewViewModel();
  
  /**
   * 图片加载错误状态
   * 记录当前卡片的图片是否加载失败
   */
  @Local imageLoadError: boolean = false;
  
  /**
   * 页面构建方法
   */
  build() {
    NavDestination() {
      Column() {
        // 顶部操作栏
        this.TopBar();
        
        // 卡片翻转容器
        if (this.cardDetailViewModel.currentCard) {
          this.FlipCardContainer();
        } else {
          // 加载中或卡片不存在
          this.EmptyState();
        }
        
        // 底部复习按钮（仅在显示答案时可见）
        if (this.cardDetailViewModel.isShowingAnswer && this.cardDetailViewModel.currentCard) {
          this.ReviewButtons();
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F7F8FA')
    }
    .title('卡片详情')
    .onReady((context: NavDestinationContext) => {
      // 从导航参数中获取cardId
      const params = context.pathInfo.param as Record<string, Object>;
      let cardId = '';
      if (params && params['cardId']) {
        cardId = params['cardId'] as string;
      }
      
      // 加载卡片数据
      this.cardDetailViewModel.loadCard(cardId);
      
      // 初始化ReviewViewModel的cardId
      this.reviewViewModel.currentCardId = cardId;
      
      // 重置图片错误状态
      this.imageLoadError = false;
    })
  }
  
  /**
   * 顶部操作栏组件
   */
  @Builder
  TopBar() {
    Row() {
      // AI辅导按钮
      Button('问小艺')
        .fontSize(16)
        .fontColor('#1F6FEB')
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          if (this.cardDetailViewModel.currentCard) {
            NavigationManager.navigateToAITutor(this.cardDetailViewModel.currentCard.id);
          }
        })

      Blank()

      // 编辑按钮
      Button('编辑')
        .fontSize(16)
        .fontColor('#1F6FEB')
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.cardDetailViewModel.navigateToEdit();
        })
      
      Blank()
      
      // 删除按钮
      Button('删除')
        .fontSize(16)
        .fontColor('#FF3B30')
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.cardDetailViewModel.deleteCard();
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }
  
  /**
   * 卡片翻转容器组件
   * 
   * 使用rotate3d变换实现3D翻转效果
   * 根据isShowingAnswer状态显示问题面或答案面
   */
  @Builder
  FlipCardContainer() {
    Column() {
      Stack() {
        // 问题面
        if (!this.cardDetailViewModel.isShowingAnswer) {
          this.QuestionSide();
        }
        
        // 答案面
        if (this.cardDetailViewModel.isShowingAnswer) {
          this.AnswerSide();
        }
      }
      .width('100%')
      .height(400)
      .margin({ top: 24, left: 16, right: 16 })
      .rotate({
        x: 0,
        y: 1,
        z: 0,
        angle: this.cardDetailViewModel.rotationAngle,
        centerX: '50%',
        centerY: '50%'
      })
      .onClick(() => {
        // 点击卡片触发翻转动画
        this.cardDetailViewModel.flipCard();
      })
    }
    .width('100%')
    .layoutWeight(1)
  }
  
  /**
   * 问题面布局组件
   * 
   * 显示问题文本和图片（如果有）
   */
  @Builder
  QuestionSide() {
    Column({ space: 16 }) {
      // 问题标签
      Text('问题')
        .fontSize(14)
        .fontColor('#999999')
        .fontWeight(FontWeight.Medium)
      
      // 问题文本
      Text(this.cardDetailViewModel.currentCard?.question || '')
        .fontSize(20)
        .fontColor('#333333')
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .width('100%')
      
      // 图片（如果有）
      if (this.cardDetailViewModel.currentCard?.hasImage()) {
        if (this.imageLoadError) {
          // 图片加载失败，显示占位图标
          Column() {
            Text('🖼️')
              .fontSize(64)
            Text('图片加载失败')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .width('100%')
          .height(200)
          .borderRadius(12)
          .backgroundColor('#F0F0F0')
          .justifyContent(FlexAlign.Center)
        } else {
          // 正常显示图片
          Image(this.cardDetailViewModel.currentCard.imageUri)
            .width('100%')
            .height(200)
            .borderRadius(12)
            .objectFit(ImageFit.Contain)
            .onError(() => {
              // 图片加载失败时的回调
              this.imageLoadError = true;
            })
        }
      }
      
      // 提示文字
      Text('点击卡片查看答案')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ top: 'auto' })
    }
    .width('100%')
    .height('100%')
    .padding(24)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .shadow({
      radius: 12,
      color: '#1F000000',
      offsetX: 0,
      offsetY: 4
    })
    .justifyContent(FlexAlign.Start)
  }
  
  /**
   * 答案面布局组件
   * 
   * 显示答案文本
   * 
   * Bug修复: 添加反向旋转变换以抵消父容器FlipCardContainer的旋转效果
   * 当父容器旋转180度时，答案面应用-180度旋转，使文本保持正立显示
   */
  @Builder
  AnswerSide() {
    Column({ space: 16 }) {
      // 答案标签
      Text('答案')
        .fontSize(14)
        .fontColor('#999999')
        .fontWeight(FontWeight.Medium)
      
      // 答案文本
      Text(this.cardDetailViewModel.currentCard?.answer || '')
        .fontSize(18)
        .fontColor('#333333')
        .lineHeight(28)
        .width('100%')
      
      // 提示文字
      Text('点击卡片返回问题')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ top: 'auto' })
    }
    .width('100%')
    .height('100%')
    .padding(24)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .shadow({
      radius: 12,
      color: '#1F000000',
      offsetX: 0,
      offsetY: 4
    })
    .justifyContent(FlexAlign.Start)
    .rotate({
      x: 0,
      y: 1,
      z: 0,
      angle: -this.cardDetailViewModel.rotationAngle,
      centerX: '50%',
      centerY: '50%'
    })
  }
  
  /**
   * 复习按钮组件
   * 
   * 显示"会了"和"还需复习"按钮
   * 仅在显示答案时可见
   */
  @Builder
  ReviewButtons() {
    Row({ space: 16 }) {
      // "还需复习"按钮
      Button('还需复习')
        .fontSize(16)
        .fontColor('#FF9500')
        .backgroundColor('#FFF3E0')
        .layoutWeight(1)
        .height(48)
        .borderRadius(12)
        .onClick(() => {
          this.reviewViewModel.markAsNeedsReview();
        })
      
      // "会了"按钮
      Button('会了')
        .fontSize(16)
        .fontColor('#34C759')
        .backgroundColor('#E8F5E9')
        .layoutWeight(1)
        .height(48)
        .borderRadius(12)
        .onClick(() => {
          this.reviewViewModel.markAsMastered();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 24 })
  }
  
  /**
   * 空状态组件
   * 
   * 当卡片不存在或加载失败时显示
   */
  @Builder
  EmptyState() {
    Column({ space: 16 }) {
      Text('卡片不存在')
        .fontSize(18)
        .fontColor('#666666')
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }
}
