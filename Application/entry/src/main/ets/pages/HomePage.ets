import { MemoryCard } from '../models/MemoryCard';
import ReviewStatus from '../models/ReviewStatus';
import { HomeDashboardViewModel } from '../viewmodels/HomeDashboardViewModel';
import { CardListPageBuilder, CardListPageController } from './CardListPage';
import { AITutorPageBuilder } from '../modules/ai-tutor/AITutorPage';
import { ProfilePageBuilder, ProfilePageController } from './ProfilePage';

@Builder
export function HomePageBuilder() {
  HomePage();
}

@Entry
@ComponentV2
struct HomePage {
  @Local currentTabIndex: number = 0;
  @Local dashboardViewModel: HomeDashboardViewModel = new HomeDashboardViewModel();

  private cardListController: CardListPageController = new CardListPageController();
  private profileController: ProfilePageController = new ProfilePageController();

  aboutToAppear(): void {
    this.dashboardViewModel.loadDashboard();
  }

  build() {
    NavDestination() {
      Tabs({ index: this.currentTabIndex }) {
        TabContent() {
          this.DashboardTab();
        }
        .tabBar(this.TabBarBuilder(0, '首页'))
        .onWillShow(() => {
          this.dashboardViewModel.refresh();
        })

        TabContent() {
          CardListPageBuilder(this.cardListController);
        }
        .tabBar(this.TabBarBuilder(1, '卡片'))
        .onWillShow(() => {
          this.cardListController.refresh();
        })

        TabContent() {
          AITutorPageBuilder();
        }
        .tabBar(this.TabBarBuilder(2, '小艺'))

        TabContent() {
          ProfilePageBuilder(this.profileController);
        }
        .tabBar(this.TabBarBuilder(3, '我的'))
        .onWillShow(() => {
          this.profileController.refresh();
        })
      }
      .width('100%')
      .height('100%')
      .barPosition(BarPosition.End)
      .animationDuration(250)
      .onChange((index: number) => {
        this.currentTabIndex = index;
      })
      .backgroundColor('#F7F8FA')
    }
    .title('AI记忆助教')
    .hideTitleBar(true)
  }

  @Builder
  DashboardTab() {
    Scroll() {
      Column({ space: 16 }) {
        this.DashboardHeader();
        this.TodayActionCard();
        this.StatsGrid();
        this.ActionGrid();
        this.RecentCards();
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  @Builder
  DashboardHeader() {
    Row() {
      Column({ space: 6 }) {
        Text('AI记忆助教')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#15171A')
        Text('把知识点变成可复习、可追问、可巩固的卡片')
          .fontSize(13)
          .fontColor('#6B7280')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('刷新')
        .height(34)
        .fontSize(13)
        .fontColor('#1F6FEB')
        .backgroundColor('#EAF2FF')
        .borderRadius(8)
        .onClick(() => {
          this.dashboardViewModel.refresh();
        })
    }
    .width('100%')
  }

  @Builder
  TodayActionCard() {
    Column({ space: 14 }) {
      Row() {
        Column({ space: 6 }) {
          Text(this.dashboardViewModel.recommendedTitle)
            .fontSize(21)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text(this.dashboardViewModel.recommendedSubtitle)
            .fontSize(13)
            .fontColor('#DCEBFF')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text(`${this.dashboardViewModel.masteryRate}%`)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width('100%')

      Progress({
        value: this.dashboardViewModel.masteryRate,
        total: 100,
        type: ProgressType.Linear
      })
        .width('100%')
        .height(6)
        .color('#FFFFFF')
        .backgroundColor('#4F93F7')

      Row({ space: 12 }) {
        Button('开始复习')
          .layoutWeight(1)
          .height(44)
          .fontSize(15)
          .fontColor('#1F6FEB')
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .onClick(() => {
            this.dashboardViewModel.navigateToQuickReview();
          })

        Button('问小艺')
          .layoutWeight(1)
          .height(44)
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor('#2A6FD6')
          .borderRadius(8)
          .onClick(() => {
            this.dashboardViewModel.navigateToAITutor();
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(18)
    .backgroundColor('#1F6FEB')
    .borderRadius(8)
  }

  @Builder
  StatsGrid() {
    Row({ space: 10 }) {
      this.StatCard('总卡片', this.dashboardViewModel.totalCards.toString(), '#1F6FEB');
      this.StatCard('待复习', this.dashboardViewModel.needsReviewCards.toString(), '#B54708');
      this.StatCard('今日已练', this.dashboardViewModel.todayReviewedCards.toString(), '#2E7D32');
    }
    .width('100%')
  }

  @Builder
  StatCard(label: string, value: string, color: string) {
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
    .padding({ top: 14, bottom: 14 })
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
  }

  @Builder
  ActionGrid() {
    Row({ space: 12 }) {
      this.ActionButton('创建卡片', '记录新知识', '#EAF2FF', '#1F6FEB', () => {
        this.dashboardViewModel.navigateToCreate();
      });
      this.ActionButton('AI讲解', '追问难点', '#EEF6F1', '#2E7D32', () => {
        this.dashboardViewModel.navigateToAITutor();
      });
    }
    .width('100%')
  }

  @Builder
  ActionButton(title: string, subtitle: string, background: string, color: string, onClick: () => void) {
    Button() {
      Column({ space: 5 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(color)
        Text(subtitle)
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
    }
    .layoutWeight(1)
    .height(74)
    .padding(14)
    .backgroundColor(background)
    .borderRadius(8)
    .onClick(onClick)
  }

  @Builder
  RecentCards() {
    Column({ space: 10 }) {
      Row() {
        Text('最近学习')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#15171A')
        Blank()
        Button('查看全部')
          .fontSize(13)
          .fontColor('#1F6FEB')
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.currentTabIndex = 1;
          })
      }
      .width('100%')

      if (this.dashboardViewModel.recentCards.length === 0) {
        this.EmptyRecent();
      } else {
        ForEach(this.dashboardViewModel.recentCards, (card: MemoryCard) => {
          this.RecentCardItem(card);
        }, (card: MemoryCard) => card.id)
      }
    }
    .width('100%')
  }

  @Builder
  EmptyRecent() {
    Column({ space: 10 }) {
      Text('还没有卡片')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#15171A')
      Text('先创建一张卡片，小艺会帮你把它变成复习材料')
        .fontSize(13)
        .fontColor('#6B7280')
        .textAlign(TextAlign.Center)
      Button('创建第一张')
        .height(40)
        .fontSize(14)
        .fontColor('#FFFFFF')
        .backgroundColor('#1F6FEB')
        .borderRadius(8)
        .onClick(() => {
          this.dashboardViewModel.navigateToCreate();
        })
    }
    .width('100%')
    .padding(18)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
  }

  @Builder
  RecentCardItem(card: MemoryCard) {
    Row({ space: 12 }) {
      Column() {
        Text(card.reviewStatus === ReviewStatus.MASTERED ? '已掌握' : '复习中')
          .fontSize(11)
          .fontColor(card.reviewStatus === ReviewStatus.MASTERED ? '#2E7D32' : '#B54708')
      }
      .width(58)
      .height(34)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(card.reviewStatus === ReviewStatus.MASTERED ? '#EEF6F1' : '#FFF4E5')
      .borderRadius(6)

      Column({ space: 5 }) {
        Text(card.question)
          .fontSize(15)
          .fontColor('#15171A')
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(card.answer)
          .fontSize(12)
          .fontColor('#6B7280')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .onClick(() => {
      this.dashboardViewModel.navigateToCard(card.id);
    })
  }

  @Builder
  TabBarBuilder(index: number, title: string) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontColor(this.currentTabIndex === index ? '#1F6FEB' : '#7A828E')
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Regular)
    }
    .width('100%')
    .height(52)
    .justifyContent(FlexAlign.Center)
  }
}
