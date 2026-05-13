import { describe, it, expect } from '@ohos/hypium';
import AITutorViewModel from '../main/ets/modules/ai-tutor/AITutorViewModel';
import { MockTutorProvider } from '../main/ets/modules/ai-tutor/AITutorProviders';

export default function aiTutorViewModelTest() {
  describe('AITutorViewModel', () => {
    it('should initialize with greeting message', 0, () => {
      const viewModel = new AITutorViewModel(new MockTutorProvider());

      viewModel.initialize();

      expect(viewModel.messages.length).assertEqual(1);
      expect(viewModel.messages[0].content).assertContain('AI 记忆助教');
    });

    it('should reject empty message', 0, async () => {
      const viewModel = new AITutorViewModel(new MockTutorProvider());

      await viewModel.sendMessage('   ');

      expect(viewModel.errorMessage).assertEqual('请输入想学习的问题');
      expect(viewModel.messages.length).assertEqual(0);
    });

    it('should append user and mock AI message', 0, async () => {
      const viewModel = new AITutorViewModel(new MockTutorProvider());
      viewModel.initialize();

      await viewModel.sendMessage('什么是 MVVM');

      expect(viewModel.messages.length).assertLargerOrEqual(3);
      expect(viewModel.messages[1].content).assertEqual('什么是 MVVM');
      expect(viewModel.messages[2].content).assertContain('定义');
    });

    it('should expose suggested card from mock provider', 0, async () => {
      const viewModel = new AITutorViewModel(new MockTutorProvider());

      await viewModel.sendMessage('生成一张 ArkTS 卡片');

      const lastIndex = viewModel.messages.length - 1;
      expect(viewModel.messages[lastIndex].hasSuggestedCard()).assertEqual(true);
      expect(viewModel.messages[lastIndex].suggestedQuestion).assertContain('ArkTS');
    });
  });
}
