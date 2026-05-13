/**
 * 桌面服务卡片配置接口（预留）
 * 
 * 模块说明：
 * 本模块为未来的桌面服务卡片（Desktop Widget）功能预留配置接口。
 * 桌面服务卡片是鸿蒙系统的小组件功能，可以在桌面上显示应用的关键信息。
 * 
 * 功能定位：
 * - 配置桌面卡片的显示内容和行为
 * - 控制数据刷新频率和更新策略
 * - 定义卡片的视觉主题和样式
 * 
 * 预期展示内容：
 * 1. 待复习卡片数量：显示当前处于"需复习"状态的记忆卡片总数
 * 2. 随机卡片预览：从待复习卡片中随机选择一张，显示其问题文本
 * 3. 快速跳转入口：点击卡片可直接跳转到应用的复习页面
 * 
 * 数据同步机制：
 * - 从CardRepository读取卡片数据
 * - 监听主应用的数据变化事件
 * - 定时刷新桌面卡片内容（可配置刷新间隔）
 * - 使用鸿蒙FormExtensionAbility实现数据共享
 * 
 * 实现要点：
 * - 需要在module.json5中配置FormExtensionAbility
 * - 需要创建对应的卡片布局文件（JSON格式）
 * - 需要实现卡片生命周期回调方法
 * - 需要处理卡片的点击事件和路由跳转
 * 
 * 相关需求：13.1, 13.2, 13.3, 13.4, 13.5, 13.6, 13.7, 13.8
 */

/**
 * 桌面服务卡片配置接口
 * 
 * 用途：
 * 定义桌面卡片的配置选项，控制卡片的显示内容和行为
 */
export interface DesktopCardConfig {
  /**
   * 是否显示待复习卡片数量
   * 
   * 说明：
   * - true: 在桌面卡片上显示待复习卡片的数量徽章
   * - false: 不显示数量信息
   * 
   * 默认值：true
   */
  showPendingCount: boolean;

  /**
   * 是否显示随机卡片内容
   * 
   * 说明：
   * - true: 从待复习卡片中随机选择一张，显示其问题文本
   * - false: 仅显示统计信息，不显示具体卡片内容
   * 
   * 默认值：true
   */
  showRandomCard: boolean;

  /**
   * 数据刷新间隔（分钟）
   * 
   * 说明：
   * - 定义桌面卡片自动刷新数据的时间间隔
   * - 最小值：5分钟（避免频繁刷新消耗资源）
   * - 最大值：60分钟（确保数据及时更新）
   * - 刷新时会重新统计待复习数量和随机选择卡片
   * 
   * 默认值：15分钟
   */
  refreshInterval: number;

  /**
   * 卡片主题色
   * 
   * 说明：
   * - 定义桌面卡片的主题颜色（十六进制颜色值）
   * - 用于卡片背景、边框、文字等视觉元素
   * - 应与应用主题保持一致
   * 
   * 默认值：'#007DFF'（鸿蒙蓝）
   */
  themeColor: string;

  /**
   * 是否启用点击跳转
   * 
   * 说明：
   * - true: 点击桌面卡片时跳转到应用的复习页面
   * - false: 禁用点击交互
   * 
   * 默认值：true
   */
  enableClickNavigation: boolean;

  /**
   * 跳转目标页面
   * 
   * 说明：
   * - 定义点击桌面卡片后跳转到应用的哪个页面
   * - 可选值：'cardList'（卡片列表）、'review'（复习页面）
   * 
   * 默认值：'cardList'
   */
  navigationTarget: 'cardList' | 'review';
}

/**
 * 配置验证结果接口
 */
export interface ConfigValidationResult {
  isValid: boolean;
  errors: string[];
}

/**
 * 默认配置
 * 
 * 提供桌面卡片的默认配置值
 */
export const DEFAULT_DESKTOP_CARD_CONFIG: DesktopCardConfig = {
  showPendingCount: true,
  showRandomCard: true,
  refreshInterval: 15,
  themeColor: '#007DFF',
  enableClickNavigation: true,
  navigationTarget: 'cardList'
};

/**
 * 配置验证函数（预留）
 * 
 * 用途：
 * 验证用户提供的配置是否有效
 * 
 * @param config - 待验证的配置对象
 * @returns 验证结果，包含是否有效和错误信息
 */
export function validateDesktopCardConfig(config: DesktopCardConfig): ConfigValidationResult {
  const errors: string[] = [];

  // 验证刷新间隔
  if (config.refreshInterval < 5) {
    errors.push('刷新间隔不能小于5分钟');
  }
  if (config.refreshInterval > 60) {
    errors.push('刷新间隔不能大于60分钟');
  }

  // 验证主题色格式
  const colorRegex = /^#[0-9A-Fa-f]{6}$/;
  if (!colorRegex.test(config.themeColor)) {
    errors.push('主题色格式无效，应为十六进制颜色值（如 #007DFF）');
  }

  return {
    isValid: errors.length === 0,
    errors: errors
  };
}
