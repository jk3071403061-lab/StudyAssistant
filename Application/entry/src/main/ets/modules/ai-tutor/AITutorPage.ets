import AITutorViewModel from './AITutorViewModel';
import AIMessage from './AIMessage';

@Builder
export function AITutorPageBuilder(cardId: string = '') {
  AITutorPage({ cardId: cardId });
}

@Entry
@ComponentV2
struct AITutorPage {
  @Param cardId: string = '';
  @Local viewModel: AITutorViewModel = new AITutorViewModel();

  aboutToAppear(): void {
    this.viewModel.initialize();
    if (this.cardId.length > 0) {
      this.viewModel.startTutoringForCard(this.cardId);
    }
  }

  build() {
    Column() {
      this.Header();

      if (this.viewModel.relatedCardId.length > 0) {
        this.CardContextBanner();
      }

      Scroll() {
        Column({ space: 12 }) {
          ForEach(this.viewModel.messages, (message: AIMessage) => {
            this.MessageBubble(message);
          }, (message: AIMessage) => message.id)

          if (this.viewModel.isAIResponding) {
            this.ThinkingBubble();
          }

          if (this.viewModel.errorMessage.length > 0) {
            this.ErrorBanner();
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)

      this.InputArea();
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F7F8FA')
  }

  @Builder
  Header() {
    Row() {
      Column({ space: 4 }) {
        Text('小艺记忆助教')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#15171A')
        Text('解释知识点、生成卡片、陪你自测')
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('新对话')
        .fontSize(13)
        .fontColor('#1F6FEB')
        .height(34)
        .padding({ left: 12, right: 12 })
        .backgroundColor('#EAF2FF')
        .borderRadius(8)
        .onClick(() => {
          this.viewModel.clearConversation();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .backgroundColor('#FFFFFF')
  }

  @Builder
  CardContextBanner() {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Text('正在辅导这张卡片')
          .fontSize(12)
          .fontColor('#6B7280')
        Text(this.viewModel.relatedCardQuestion)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#15171A')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Button('查看')
        .height(32)
        .fontSize(13)
        .fontColor('#1F6FEB')
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.viewModel.navigateToRelatedCard(this.viewModel.relatedCardId);
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 })
    .backgroundColor('#EEF6F1')
  }

  @Builder
  MessageBubble(message: AIMessage) {
    Row() {
      if (message.isUserMessage()) {
        Blank();
      }

      Column({ space: 8 }) {
        Text(message.content)
          .fontSize(15)
          .fontColor(message.isUserMessage() ? '#FFFFFF' : '#20242A')
          .lineHeight(23)

        if (message.hasSuggestedCard()) {
          Button('保存为记忆卡片')
            .height(36)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor('#2E7D32')
            .borderRadius(8)
            .onClick(() => {
              this.viewModel.createSuggestedCard(message.suggestedQuestion, message.suggestedAnswer);
            })
        }

        Text(message.getFormattedTime())
          .fontSize(10)
          .fontColor(message.isUserMessage() ? '#DDEBFF' : '#8A9099')
          .alignSelf(message.isUserMessage() ? ItemAlign.End : ItemAlign.Start)
      }
      .padding({ left: 14, right: 14, top: 12, bottom: 10 })
      .backgroundColor(message.isUserMessage() ? '#1F6FEB' : '#FFFFFF')
      .borderRadius(10)
      .constraintSize({ maxWidth: '82%' })
      .shadow({
        radius: 6,
        color: '#10000000',
        offsetX: 0,
        offsetY: 2
      })

      if (message.isAIMessage()) {
        Blank();
      }
    }
    .width('100%')
  }

  @Builder
  ThinkingBubble() {
    Row() {
      Column({ space: 6 }) {
        LoadingProgress()
          .width(24)
          .height(24)
          .color('#1F6FEB')
        Text('小艺正在整理回答')
          .fontSize(13)
          .fontColor('#6B7280')
      }
      .padding(14)
      .backgroundColor('#FFFFFF')
      .borderRadius(10)
      Blank();
    }
    .width('100%')
  }

  @Builder
  ErrorBanner() {
    Row({ space: 10 }) {
      Text(this.viewModel.errorMessage)
        .fontSize(13)
        .fontColor('#B42318')
        .layoutWeight(1)
      Button('重试')
        .height(32)
        .fontSize(13)
        .fontColor('#B42318')
        .backgroundColor('#FEE4E2')
        .borderRadius(8)
        .onClick(() => {
          this.viewModel.retryLastMessage();
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFF4F2')
    .borderRadius(8)
  }

  @Builder
  InputArea() {
    Row({ space: 10 }) {
      TextArea({ placeholder: '问小艺：解释这张卡片，或把知识点生成卡片', text: this.viewModel.currentInput })
        .layoutWeight(1)
        .height(48)
        .fontSize(15)
        .backgroundColor('#F0F2F5')
        .borderRadius(10)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .onChange((value: string) => {
          this.viewModel.currentInput = value;
        })

      Button('发送')
        .width(64)
        .height(48)
        .fontSize(15)
        .fontColor('#FFFFFF')
        .backgroundColor(this.viewModel.canSend ? '#1F6FEB' : '#B7C2D0')
        .borderRadius(10)
        .enabled(this.viewModel.canSend)
        .onClick(() => {
          this.viewModel.sendCurrentInput();
        })
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor('#FFFFFF')
  }
}
