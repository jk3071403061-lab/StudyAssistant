import { describe, it, expect } from '@ohos/hypium';
import { IdGenerator } from '../main/ets/utils/IdGenerator';

export default function idGeneratorTest() {
  describe('IdGenerator', () => {
    it('should generate ID with correct format', 0, () => {
      const id = IdGenerator.generate();
      
      // 验证ID格式: card_${timestamp}_${random}_${counter}
      expect(id).assertContain('card_');
      
      // 验证ID包含下划线分隔的4个部分
      const parts = id.split('_');
      expect(parts.length).assertEqual(4);
      expect(parts[0]).assertEqual('card');
    });

    it('should generate unique IDs', 0, () => {
      const id1 = IdGenerator.generate();
      const id2 = IdGenerator.generate();
      
      // 两个连续生成的ID应该不同(通过比较字符串不相等)
      const areEqual = (id1 === id2);
      expect(areEqual).assertEqual(false);
    });

    it('should generate IDs with numeric components', 0, () => {
      const id = IdGenerator.generate();
      const parts = id.split('_');
      
      // timestamp部分应该是数字
      const timestamp = parseInt(parts[1]);
      expect(timestamp).assertLargerOrEqual(0);
      
      // random部分应该是数字
      const random = parseInt(parts[2]);
      expect(random).assertLargerOrEqual(0);
      expect(random).assertLess(10000);
      
      // counter部分应该是数字
      const counter = parseInt(parts[3]);
      expect(counter).assertLargerOrEqual(0);
      expect(counter).assertLess(10000);
    });

    it('should increment counter on each generation', 0, () => {
      const id1 = IdGenerator.generate();
      const id2 = IdGenerator.generate();
      const id3 = IdGenerator.generate();
      
      const counter1 = parseInt(id1.split('_')[3]);
      const counter2 = parseInt(id2.split('_')[3]);
      const counter3 = parseInt(id3.split('_')[3]);
      
      // 计数器应该递增
      expect(counter2).assertLargerOrEqual(counter1);
      expect(counter3).assertLargerOrEqual(counter2);
    });
  });
}
