import { MemoryCard } from '../models/MemoryCard';
import { NavigationManager } from '../infrastructure/NavigationManager';
import { CardDisplayParams, QuickReviewViewModel } from '../viewmodels/QuickReviewViewModel';

@Builder
export function QuickReviewPageBuilder() {
  QuickReviewPage();
}

@Entry
@ComponentV2
struct QuickReviewPage {
  @Local viewModel: QuickReviewViewModel = new QuickReviewViewModel();
  @Local imageErrorMap: Map<string, boolean> = new Map();

  private readonly swipeThreshold: number = 100;

  build() {
    NavDestination() {
      Column() {
        this.Header();

        if (this.viewModel.isLoading) {
          this.LoadingState();
        } else if (this.viewModel.hasActiveCard) {
          this.CardStackContainer();
          this.ActionButtons();
        } else if (this.viewModel.isComplete) {
          this.CompletionState();
        } else {
          this.EmptyState();
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F7F8FA')
    }
    .title('快速复习')
    .hideTitleBar(true)
    .onReady(() => {
      this.viewModel.loadReviewCards();
    })
  }

  @Builder
  Header() {
    Column({ space: 10 }) {
      Row() {
        Button('返回')
          .height(34)
          .fontSize(13)
          .fontColor('#1F6FEB')
          .backgroundColor('#EAF2FF')
          .borderRadius(8)
          .onClick(() => {
            NavigationManager.goBack();
          })

        Blank()

        Text(`${this.viewModel.reviewedCount} / ${this.viewModel.reviewCards.length}`)
          .fontSize(15)
          .fontColor('#6B7280')
      }
      .width('100%')

      Progress({
        value: this.viewModel.reviewedCount,
        total: Math.max(this.viewModel.reviewCards.length, 1),
        type: ProgressType.Linear
      })
        .width('100%')
        .height(6)
        .color('#1F6FEB')
        .backgroundColor('#E5E7EB')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 12 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  CardStackContainer() {
    Stack({ alignContent: Alignment.Center }) {
      ForEach(this.viewModel.cardParams.slice().reverse(), (params: CardDisplayParams, index: number) => {
        this.CardItem(params, index === this.viewModel.cardParams.length - 1);
      }, (params: CardDisplayParams) => params.card.id)
    }
    .width('100%')
    .layoutWeight(1)
    .padding({ left: 16, right: 16, top: 26, bottom: 18 })
  }

  @Builder
  CardItem(params: CardDisplayParams, isTopCard: boolean) {
    Column({ space: 16 }) {
      Text(this.viewModel.isShowingAnswer && isTopCard ? '答案' : '问题')
        .fontSize(13)
        .fontColor('#6B7280')
        .fontWeight(FontWeight.Medium)

      Column({ space: 14 }) {
        Text(this.viewModel.isShowingAnswer && isTopCard ? params.card.answer : params.card.question)
          .fontSize(22)
          .fontColor('#15171A')
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .lineHeight(30)
          .maxLines(7)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        if (!this.viewModel.isShowingAnswer && params.card.hasImage() && isTopCard) {
          this.CardImage(params.card);
        }
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      if (isTopCard) {
        Text(this.viewModel.isShowingAnswer ? '左滑继续复习，右滑标记掌握' : '点击卡片查看答案')
          .fontSize(13)
          .fontColor('#6B7280')
      }
    }
    .width('88%')
    .height('72%')
    .padding(24)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .shadow({
      radius: 12,
      color: '#16000000',
      offsetX: 0,
      offsetY: 4
    })
    .scale({ x: params.scale, y: params.scale })
    .offset({
      x: isTopCard ? this.viewModel.dragOffsetX : params.offsetX,
      y: params.offsetY
    })
    .opacity(params.opacity)
    .zIndex(params.zIndex)
    .rotate({ angle: isTopCard ? this.viewModel.dragRotation : params.rotation })
    .onClick(() => {
      if (isTopCard && !this.viewModel.isAnimating) {
        this.viewModel.toggleAnswer();
      }
    })
    .gesture(
      isTopCard ? PanGesture()
        .onActionUpdate((event: GestureEvent) => {
          if (this.viewModel.isShowingAnswer && !this.viewModel.isAnimating) {
            this.viewModel.updateDrag(event.offsetX);
          }
        })
        .onActionEnd((event: GestureEvent) => {
          if (this.viewModel.isShowingAnswer && !this.viewModel.isAnimating) {
            this.handleSwipeEnd(event.offsetX);
          }
        }) : undefined
    )
  }

  @Builder
  CardImage(card: MemoryCard) {
    if (this.imageErrorMap.get(card.id)) {
      Column() {
        Text('图片加载失败')
          .fontSize(13)
          .fontColor('#6B7280')
      }
      .width('100%')
      .height(150)
      .borderRadius(8)
      .backgroundColor('#F0F2F5')
      .justifyContent(FlexAlign.Center)
    } else {
      Image(card.imageUri)
        .width('100%')
        .height(150)
        .borderRadius(8)
        .objectFit(ImageFit.Contain)
        .onError(() => {
          this.imageErrorMap.set(card.id, true);
        })
    }
  }

  @Builder
  ActionButtons() {
    Row({ space: 14 }) {
      this.ReviewButton('还需复习', '#B54708', '#FFF4E5', false);
      this.ReviewButton(this.viewModel.isShowingAnswer ? '回到问题' : '查看答案', '#1F6FEB', '#EAF2FF', true);
      this.ReviewButton('已掌握', '#2E7D32', '#EEF6F1', false, true);
    }
    .width('100%')
    .padding({ left: 16, right: 16, bottom: 28 })
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  ReviewButton(title: string, color: string, background: string, isFlip: boolean, isMastered: boolean = false) {
    Button(title)
      .layoutWeight(1)
      .height(48)
      .fontSize(14)
      .fontColor(color)
      .backgroundColor(background)
      .borderRadius(8)
      .enabled(isFlip || (this.viewModel.isShowingAnswer && !this.viewModel.isAnimating))
      .opacity(isFlip || this.viewModel.isShowingAnswer ? 1 : 0.5)
      .onClick(() => {
        if (isFlip) {
          this.viewModel.toggleAnswer();
        } else if (this.viewModel.isShowingAnswer && !this.viewModel.isAnimating) {
          this.swipeCard(isMastered);
        }
      })
  }

  @Builder
  LoadingState() {
    Column({ space: 12 }) {
      LoadingProgress()
        .width(36)
        .height(36)
        .color('#1F6FEB')
      Text('正在加载复习卡片')
        .fontSize(15)
        .fontColor('#6B7280')
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  EmptyState() {
    Column({ space: 14 }) {
      Text('暂无可复习卡片')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#15171A')
      Text('先创建几张卡片，再回来做一轮快速巩固')
        .fontSize(14)
        .fontColor('#6B7280')
        .textAlign(TextAlign.Center)
      Button('返回首页')
        .height(42)
        .fontSize(15)
        .fontColor('#FFFFFF')
        .backgroundColor('#1F6FEB')
        .borderRadius(8)
        .onClick(() => {
          NavigationManager.goBack();
        })
    }
    .width('100%')
    .layoutWeight(1)
    .padding(24)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  CompletionState() {
    Column({ space: 18 }) {
      Text('复习完成')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#15171A')
      Text(`本轮掌握率 ${this.viewModel.masteryPercent}%`)
        .fontSize(15)
        .fontColor('#6B7280')

      Row({ space: 10 }) {
        this.ResultStat('已复习', this.viewModel.reviewedCount.toString(), '#1F6FEB');
        this.ResultStat('已掌握', this.viewModel.masteredCount.toString(), '#2E7D32');
      }
      .width('80%')

      Row({ space: 12 }) {
        Button('再来一轮')
          .layoutWeight(1)
          .height(44)
          .fontSize(15)
          .fontColor('#1F6FEB')
          .backgroundColor('#EAF2FF')
          .borderRadius(8)
          .onClick(() => {
            this.viewModel.restart();
          })

        Button('返回')
          .layoutWeight(1)
          .height(44)
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor('#1F6FEB')
          .borderRadius(8)
          .onClick(() => {
            NavigationManager.goBack();
          })
      }
      .width('80%')
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  ResultStat(label: string, value: string, color: string) {
    Column({ space: 6 }) {
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(12)
        .fontColor('#6B7280')
    }
    .layoutWeight(1)
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
  }

  private handleSwipeEnd(offsetX: number): void {
    if (Math.abs(offsetX) > this.swipeThreshold) {
      this.swipeCard(offsetX > 0);
    } else {
      this.resetCardPosition();
    }
  }

  private swipeCard(isMastered: boolean): void {
    this.viewModel.isAnimating = true;
    animateTo({
      duration: 280,
      curve: Curve.EaseOut
    }, () => {
      this.viewModel.dragOffsetX = isMastered ? 500 : -500;
      this.viewModel.dragRotation = isMastered ? 28 : -28;
    });

    setTimeout(async () => {
      await this.viewModel.markCurrentCard(isMastered);
      this.viewModel.moveToNextCard();
    }, 280);
  }

  private resetCardPosition(): void {
    animateTo({
      duration: 180,
      curve: Curve.EaseOut
    }, () => {
      this.viewModel.resetDrag();
    });
  }
}
