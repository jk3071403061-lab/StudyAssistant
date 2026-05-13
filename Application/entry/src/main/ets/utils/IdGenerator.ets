/**
 * ID生成器工具类
 * 使用时间戳、随机数和计数器生成唯一ID
 * 
 * ID格式: card_${timestamp}_${random}_${counter}
 * - timestamp: 当前时间戳(毫秒)
 * - random: 0-9999之间的随机数
 * - counter: 0-9999之间的循环计数器
 * 
 * 需求: 1.6
 */
export class IdGenerator {
  /**
   * 静态计数器，用于确保同一时间戳内生成的ID唯一性
   * 范围: 0-9999，超过后循环
   */
  private static counter: number = 0;

  /**
   * 生成唯一ID
   * 
   * @returns 格式为 card_${timestamp}_${random}_${counter} 的唯一标识符
   * 
   * @example
   * const id1 = IdGenerator.generate(); // "card_1704441600000_5678_0"
   * const id2 = IdGenerator.generate(); // "card_1704441600001_1234_1"
   */
  static generate(): string {
    // 获取当前时间戳(毫秒)
    const timestamp = Date.now();

    // 生成0-9999之间的随机数
    const random = Math.floor(Math.random() * 10000);

    // 递增计数器并循环(0-9999)
    IdGenerator.counter = (IdGenerator.counter + 1) % 10000;

    // 返回组合的唯一ID
    return `card_${timestamp}_${random}_${IdGenerator.counter}`;
  }
}
