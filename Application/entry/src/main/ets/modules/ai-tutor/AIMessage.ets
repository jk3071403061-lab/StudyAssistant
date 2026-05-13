import { IdGenerator } from '../../utils/IdGenerator';
import MessageType from './MessageType';

@ObservedV2
export default class AIMessage {
  @Trace id: string;
  @Trace content: string;
  @Trace type: MessageType;
  @Trace timestamp: number;
  @Trace relatedCardId: string;
  @Trace suggestedQuestion: string;
  @Trace suggestedAnswer: string;

  constructor(
    content: string,
    type: MessageType,
    relatedCardId: string = '',
    suggestedQuestion: string = '',
    suggestedAnswer: string = ''
  ) {
    this.id = `msg_${IdGenerator.generate()}`;
    this.content = content;
    this.type = type;
    this.timestamp = Date.now();
    this.relatedCardId = relatedCardId;
    this.suggestedQuestion = suggestedQuestion;
    this.suggestedAnswer = suggestedAnswer;
  }

  hasRelatedCard(): boolean {
    return this.relatedCardId.length > 0;
  }

  hasSuggestedCard(): boolean {
    return this.suggestedQuestion.length > 0 && this.suggestedAnswer.length > 0;
  }

  isUserMessage(): boolean {
    return this.type === MessageType.USER;
  }

  isAIMessage(): boolean {
    return this.type === MessageType.AI;
  }

  getFormattedTime(): string {
    const date = new Date(this.timestamp);
    const hours = date.getHours().toString().padStart(2, '0');
    const minutes = date.getMinutes().toString().padStart(2, '0');
    return `${hours}:${minutes}`;
  }
}
