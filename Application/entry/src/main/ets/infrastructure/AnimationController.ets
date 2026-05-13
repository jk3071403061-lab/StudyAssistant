/**
 * 动画控制器
 * 
 * 封装卡片翻转动画逻辑，使用鸿蒙animateTo API实现3D翻转效果
 * 提供统一的动画配置和执行接口
 * 
 * 需求: 14.1, 14.2, 14.3, 14.4, 14.5, 14.6, 14.7, 14.8
 */
import { curves } from '@kit.ArkUI';
import { ErrorHandler } from './ErrorHandler';

/**
 * AnimationController类
 * 
 * 提供卡片翻转动画的执行和控制功能
 * 所有方法都是静态方法，可以在任何地方直接调用
 */
export class AnimationController {
  /**
   * 动画持续时间（毫秒）
   * 
   * 设置为400毫秒，提供流畅的翻转体验
   * 符合需求14.2：动画在300-500毫秒内完成
   */
  private static readonly ANIMATION_DURATION: number = 400;
  
  /**
   * 动画缓动曲线
   * 
   * 使用EaseInOut曲线实现平滑的动画效果
   * 符合需求14.3：使用缓动函数实现平滑的动画曲线
   */
  private static readonly ANIMATION_CURVE = curves.interpolatingSpring(10, 1, 228, 30);
  
  /**
   * 执行翻转动画
   * 
   * 使用鸿蒙animateTo API执行卡片翻转动画
   * 动画执行期间会调用onUpdate回调更新旋转角度
   * 动画完成后会调用onComplete回调
   * 
   * 如果动画执行失败，会降级处理：直接切换到目标状态（无动画）
   * 
   * @param currentAngle - 当前旋转角度（度数）
   * @param onUpdate - 角度更新回调函数，用于更新UI状态
   * @param onComplete - 动画完成回调函数
   * 
   * @example
   * AnimationController.executeFlipAnimation(
   *   this.rotationAngle,
   *   (angle) => { this.rotationAngle = angle; },
   *   () => { this.isFlipping = false; }
   * );
   * 
   * 需求映射：
   * - 14.1: 使用鸿蒙动画API实现3D翻转效果
   * - 14.2: 在400毫秒内完成动画
   * - 14.3: 使用缓动函数实现平滑的动画曲线
   * - 14.4: 动画执行期间禁止重复触发（由调用方的isFlipping标志控制）
   * - 14.5: 在翻转中点切换显示内容（由调用方根据角度判断）
   * - 14.6: 支持正向翻转（问题到答案）
   * - 14.7: 支持反向翻转（答案到问题）
   * - 14.8: 动画完成后恢复用户交互能力（通过onComplete回调）
   */
  static executeFlipAnimation(
    currentAngle: number,
    onUpdate: (angle: number) => void,
    onComplete: () => void
  ): void {
    try {
      // 计算目标旋转角度
      const targetAngle = AnimationController.calculateTargetAngle(currentAngle);
      
      // 执行动画
      animateTo({
        duration: AnimationController.ANIMATION_DURATION,
        curve: AnimationController.ANIMATION_CURVE,
        onFinish: onComplete
      }, () => {
        // 在动画上下文中更新旋转角度
        onUpdate(targetAngle);
      });
    } catch (error) {
      // 动画执行失败时的降级处理
      ErrorHandler.logError(error as Error, 'AnimationController.executeFlipAnimation');
      
      // 降级：直接切换到目标状态（无动画）
      const targetAngle = AnimationController.calculateTargetAngle(currentAngle);
      onUpdate(targetAngle);
      onComplete();
    }
  }
  
  /**
   * 计算目标旋转角度
   * 
   * 根据当前角度计算下一个翻转目标角度
   * 翻转逻辑：
   * - 当前角度为0度（显示问题面）→ 目标角度180度（显示答案面）
   * - 当前角度为180度（显示答案面）→ 目标角度360度（回到问题面）
   * - 当前角度为360度 → 重置为0度，然后翻转到180度
   * 
   * @param currentAngle - 当前旋转角度（度数）
   * @returns 目标旋转角度（度数）
   * 
   * @example
   * calculateTargetAngle(0)   // 返回 180
   * calculateTargetAngle(180) // 返回 360
   * calculateTargetAngle(360) // 返回 180（重置后）
   * 
   * 需求映射：
   * - 14.6: 支持正向翻转（0 → 180）
   * - 14.7: 支持反向翻转（180 → 360 → 0）
   */
  private static calculateTargetAngle(currentAngle: number): number {
    if (currentAngle === 0) {
      // 从问题面翻转到答案面
      return 180;
    } else if (currentAngle === 180) {
      // 从答案面翻转回问题面（继续旋转到360度）
      return 360;
    } else {
      // 角度为360度时，重置为0度，然后翻转到180度
      // 这样可以避免角度值无限增长
      return 180;
    }
  }
}
