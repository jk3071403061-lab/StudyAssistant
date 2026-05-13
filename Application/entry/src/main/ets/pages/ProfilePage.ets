import { ProfileViewModel } from '../viewmodels/ProfileViewModel';

export class ProfilePageController {
  private refreshCallback: (() => void) | null = null;

  setRefreshCallback(callback: () => void): void {
    this.refreshCallback = callback;
  }

  refresh(): void {
    if (this.refreshCallback) {
      this.refreshCallback();
    }
  }
}

@Builder
export function ProfilePageBuilder(controller?: ProfilePageController) {
  ProfilePage({ controller: controller });
}

@Entry
@ComponentV2
struct ProfilePage {
  @Param @Require controller?: ProfilePageController;
  @Local viewModel: ProfileViewModel = new ProfileViewModel();

  aboutToAppear(): void {
    this.viewModel.loadStatistics();
    if (this.controller) {
      this.controller.setRefreshCallback(() => {
        this.viewModel.refresh();
      });
    }
  }

  build() {
    Column() {
      this.Header();

      Scroll() {
        Column({ space: 14 }) {
          this.StatsCard();
          this.SettingsCard();
          this.AboutCard();
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 24 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  @Builder
  Header() {
    Row() {
      Column({ space: 4 }) {
        Text('我的学习')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#15171A')
        Text('云端同步、复习统计与应用设置')
          .fontSize(12)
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
          this.viewModel.refresh();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  StatsCard() {
    Column({ space: 14 }) {
      Row() {
        Text('学习概览')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#15171A')
        Blank()
        Text(`${this.viewModel.masteryRate}% 掌握`)
          .fontSize(13)
          .fontColor('#2E7D32')
      }

      Progress({
        value: this.viewModel.masteryRate,
        total: 100,
        type: ProgressType.Linear
      })
        .width('100%')
        .height(6)
        .color('#2E7D32')
        .backgroundColor('#E5E7EB')

      Row({ space: 10 }) {
        this.StatItem('总卡片', this.viewModel.totalCards.toString(), '#1F6FEB');
        this.StatItem('已掌握', this.viewModel.masteredCards.toString(), '#2E7D32');
        this.StatItem('待复习', this.viewModel.needsReviewCards.toString(), '#B54708');
        this.StatItem('今日练习', this.viewModel.todayReviewedCards.toString(), '#6B4EFF');
      }
      .width('100%')

      if (this.viewModel.statusMessage.length > 0) {
        Text(this.viewModel.statusMessage)
          .fontSize(12)
          .fontColor('#6B7280')
          .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
  }

  @Builder
  StatItem(label: string, value: string, color: string) {
    Column({ space: 5 }) {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(11)
        .fontColor('#6B7280')
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .backgroundColor('#F7F8FA')
    .borderRadius(6)
  }

  @Builder
  SettingsCard() {
    Column() {
      this.SettingItem('重新同步云端数据', '刷新卡片和统计', () => {
        this.viewModel.refresh();
      });
      Divider().color('#E5E7EB').margin({ left: 16, right: 16 });
      this.SettingItem('清除本地缓存', '不删除云端卡片', () => {
        this.viewModel.clearLocalCache();
      });
      Divider().color('#E5E7EB').margin({ left: 16, right: 16 });
      this.SettingItem('小艺配置', '后续填入智能体密钥和接口', () => {
        this.viewModel.statusMessage = '请在 XiaoyiConfigStore 中注入小艺配置';
      });
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
  }

  @Builder
  SettingItem(title: string, subtitle: string, onClick: () => void) {
    Row() {
      Column({ space: 3 }) {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#15171A')
        Text(subtitle)
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('>')
        .fontSize(16)
        .fontColor('#9AA3AF')
    }
    .width('100%')
    .height(62)
    .padding({ left: 16, right: 16 })
    .onClick(onClick)
  }

  @Builder
  AboutCard() {
    Column({ space: 8 }) {
      Text('AI记忆助教')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#15171A')
      Text('版本 1.0.0')
        .fontSize(13)
        .fontColor('#6B7280')
      Text('基于 ArkTS、MVVM、状态管理 V2 和 AGC 云数据库构建')
        .fontSize(12)
        .fontColor('#8A9099')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding(18)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
  }
}
