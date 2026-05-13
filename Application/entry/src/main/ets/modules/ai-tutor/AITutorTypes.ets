export interface SuggestedCard {
  question: string;
  answer: string;
}

export interface AITutorCardContext {
  id: string;
  question: string;
  answer: string;
  reviewStatus: string;
}

export interface AITutorHistoryItem {
  role: string;
  content: string;
}

export interface AITutorRequest {
  userMessage: string;
  cardContext: AITutorCardContext | null;
  history: AITutorHistoryItem[];
}

export interface AITutorResponse {
  text: string;
  suggestedCard: SuggestedCard | null;
  errorMessage: string;
}

export interface XiaoyiConfig {
  endpoint: string;
  apiKey: string;
  appId: string;
  agentId: string;
  authHeaderName: string;
  requestTimeoutMs: number;
}

export interface AITutorProvider {
  sendMessage(request: AITutorRequest): Promise<AITutorResponse>;
}
