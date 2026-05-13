import { http } from '@kit.NetworkKit';
import {
  AITutorProvider,
  AITutorRequest,
  AITutorResponse,
  SuggestedCard,
  XiaoyiConfig
} from './AITutorTypes';

interface XiaoyiRequestPayload {
  appId: string;
  agentId: string;
  message: string;
  cardId: string;
  cardQuestion: string;
  cardAnswer: string;
}

class XiaoyiConfigStore {
  private static config: XiaoyiConfig | null = null;

  static setConfig(config: XiaoyiConfig): void {
    XiaoyiConfigStore.config = config;
  }

  static getConfig(): XiaoyiConfig | null {
    return XiaoyiConfigStore.config;
  }

  static clear(): void {
    XiaoyiConfigStore.config = null;
  }
}

export { XiaoyiConfigStore };

export class MockTutorProvider implements AITutorProvider {
  async sendMessage(request: AITutorRequest): Promise<AITutorResponse> {
    const normalized = request.userMessage.trim();
    const hasCard = request.cardContext !== null;
    let text = '';
    let suggestedCard: SuggestedCard | null = null;

    if (hasCard && request.cardContext) {
      text = `我会围绕这张卡片来讲：${request.cardContext.question}\n\n` +
        `先把答案拆成三个层次：核心概念、容易混淆点、复习记忆法。你现在可以继续问“举个例子”或“帮我出题”。`;
      suggestedCard = {
        question: `如何解释：${request.cardContext.question}`,
        answer: `先回忆核心答案：${request.cardContext.answer}\n再补充一个自己的例子，最后用一句话总结。`
      };
    } else if (normalized.includes('生成') || normalized.includes('卡片')) {
      text = '我可以把你的问题整理成可复习的记忆卡片。下面这张草稿可以直接保存，也可以先编辑。';
      suggestedCard = {
        question: normalized,
        answer: '用自己的话写出核心定义、关键步骤和一个例子。'
      };
    } else {
      text = `我先帮你建立学习抓手：${normalized}\n\n` +
        '建议按“定义 -> 例子 -> 自测题”的顺序理解。需要的话，我也可以把它整理成一张记忆卡片。';
    }

    return {
      text: text,
      suggestedCard: suggestedCard,
      errorMessage: ''
    };
  }
}

export class XiaoyiTutorProvider implements AITutorProvider {
  async sendMessage(request: AITutorRequest): Promise<AITutorResponse> {
    const config = XiaoyiConfigStore.getConfig();
    if (!config) {
      return {
        text: '',
        suggestedCard: null,
        errorMessage: '小艺配置未设置，已切换到本地助教演示模式'
      };
    }

    const httpRequest = http.createHttp();
    const payload: XiaoyiRequestPayload = {
      appId: config.appId,
      agentId: config.agentId,
      message: request.userMessage,
      cardId: request.cardContext ? request.cardContext.id : '',
      cardQuestion: request.cardContext ? request.cardContext.question : '',
      cardAnswer: request.cardContext ? request.cardContext.answer : ''
    };

    try {
      const header: Record<string, string> = {
        'Content-Type': 'application/json'
      };
      header[config.authHeaderName] = config.apiKey;

      const response = await httpRequest.request(config.endpoint, {
        method: http.RequestMethod.POST,
        header: header,
        extraData: JSON.stringify(payload),
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: config.requestTimeoutMs,
        readTimeout: config.requestTimeoutMs
      });

      if (response.responseCode < 200 || response.responseCode >= 300) {
        return {
          text: '',
          suggestedCard: null,
          errorMessage: `小艺服务返回异常：${response.responseCode}`
        };
      }

      return {
        text: typeof response.result === 'string' ? response.result : JSON.stringify(response.result),
        suggestedCard: null,
        errorMessage: ''
      };
    } catch (error) {
      const err = error as Error;
      return {
        text: '',
        suggestedCard: null,
        errorMessage: err.message.length > 0 ? err.message : '小艺服务暂时不可用，请稍后重试'
      };
    } finally {
      httpRequest.destroy();
    }
  }
}

export function createDefaultTutorProvider(): AITutorProvider {
  if (XiaoyiConfigStore.getConfig() !== null) {
    return new XiaoyiTutorProvider();
  }
  return new MockTutorProvider();
}
