import ReviewStatus from '../../models/ReviewStatus';
import { cardRepositoryNew } from '../../data/CardRepositoryNew';
import { NavigationManager } from '../../infrastructure/NavigationManager';
import AIMessage from './AIMessage';
import MessageType from './MessageType';
import {
  AITutorCardContext,
  AITutorHistoryItem,
  AITutorProvider,
  AITutorRequest,
  AITutorResponse
} from './AITutorTypes';
import { createDefaultTutorProvider } from './AITutorProviders';

@ObservedV2
export default class AITutorViewModel {
  @Trace messages: AIMessage[] = [];
  @Trace currentInput: string = '';
  @Trace isAIResponding: boolean = false;
  @Trace relatedCardId: string = '';
  @Trace relatedCardQuestion: string = '';
  @Trace relatedCardAnswer: string = '';
  @Trace errorMessage: string = '';

  private provider: AITutorProvider = createDefaultTutorProvider();
  private lastUserMessage: string = '';
  private hasInitialized: boolean = false;

  constructor(provider?: AITutorProvider) {
    if (provider) {
      this.provider = provider;
    }
  }

  setProvider(provider: AITutorProvider): void {
    this.provider = provider;
  }

  initialize(): void {
    if (this.hasInitialized) {
      return;
    }
    this.hasInitialized = true;
    this.addAIMessage(
      '你好，我是你的 AI 记忆助教。可以帮你解释知识点、把内容整理成卡片，也可以陪你做一轮自测。'
    );
  }

  async startTutoringForCard(cardId: string): Promise<void> {
    this.initialize();
    if (cardId.trim().length === 0 || this.relatedCardId === cardId) {
      return;
    }

    const card = await cardRepositoryNew.getCardById(cardId);
    if (!card) {
      this.errorMessage = '关联卡片不存在，已切换到通用对话';
      return;
    }

    this.relatedCardId = card.id;
    this.relatedCardQuestion = card.question;
    this.relatedCardAnswer = card.answer;
    this.addAIMessage(
      `我已经读取这张卡片：${card.question}\n你可以问“详细解释”“换个例子”或“帮我出一道自测题”。`,
      card.id
    );
  }

  async sendCurrentInput(): Promise<void> {
    await this.sendMessage(this.currentInput);
  }

  async sendMessage(content: string): Promise<void> {
    const normalized = content.trim();
    if (normalized.length === 0) {
      this.errorMessage = '请输入想学习的问题';
      return;
    }
    if (this.isAIResponding) {
      return;
    }

    this.errorMessage = '';
    this.currentInput = '';
    this.lastUserMessage = normalized;
    this.addUserMessage(normalized);
    this.isAIResponding = true;

    try {
      const request: AITutorRequest = {
        userMessage: normalized,
        cardContext: this.buildCardContext(),
        history: this.buildHistory()
      };
      const response = await this.provider.sendMessage(request);
      this.handleProviderResponse(response);
    } catch (error) {
      const err = error as Error;
      this.errorMessage = err.message.length > 0 ? err.message : 'AI 助教暂时不可用，请稍后重试';
    } finally {
      this.isAIResponding = false;
    }
  }

  async retryLastMessage(): Promise<void> {
    if (this.lastUserMessage.length === 0) {
      this.errorMessage = '没有可重试的消息';
      return;
    }
    await this.sendMessage(this.lastUserMessage);
  }

  clearConversation(): void {
    this.messages = [];
    this.currentInput = '';
    this.errorMessage = '';
    this.relatedCardId = '';
    this.relatedCardQuestion = '';
    this.relatedCardAnswer = '';
    this.lastUserMessage = '';
    this.hasInitialized = false;
    this.initialize();
  }

  createSuggestedCard(question: string, answer: string): void {
    NavigationManager.navigateToCardCreate(question, answer);
  }

  navigateToRelatedCard(cardId: string): void {
    NavigationManager.navigateToCardDetail(cardId);
  }

  get canSend(): boolean {
    return this.currentInput.trim().length > 0 && !this.isAIResponding;
  }

  private handleProviderResponse(response: AITutorResponse): void {
    if (response.errorMessage.length > 0) {
      this.errorMessage = response.errorMessage;
    }

    if (response.text.length > 0) {
      const suggestedQuestion = response.suggestedCard ? response.suggestedCard.question : '';
      const suggestedAnswer = response.suggestedCard ? response.suggestedCard.answer : '';
      this.addAIMessage(response.text, this.relatedCardId, suggestedQuestion, suggestedAnswer);
      return;
    }

    this.addAIMessage('我暂时没有拿到有效回复。你可以换个问法，或稍后重试。', this.relatedCardId);
  }

  private addUserMessage(content: string): void {
    const message = new AIMessage(content, MessageType.USER, this.relatedCardId);
    this.messages = this.messages.concat([message]);
  }

  private addAIMessage(
    content: string,
    relatedCardId: string = '',
    suggestedQuestion: string = '',
    suggestedAnswer: string = ''
  ): void {
    const message = new AIMessage(content, MessageType.AI, relatedCardId, suggestedQuestion, suggestedAnswer);
    this.messages = this.messages.concat([message]);
  }

  private buildCardContext(): AITutorCardContext | null {
    if (this.relatedCardId.length === 0) {
      return null;
    }
    return {
      id: this.relatedCardId,
      question: this.relatedCardQuestion,
      answer: this.relatedCardAnswer,
      reviewStatus: ReviewStatus.NEEDS_REVIEW.toString()
    };
  }

  private buildHistory(): AITutorHistoryItem[] {
    return this.messages.map((message: AIMessage): AITutorHistoryItem => {
      return {
        role: message.isUserMessage() ? 'user' : 'assistant',
        content: message.content
      };
    });
  }
}
