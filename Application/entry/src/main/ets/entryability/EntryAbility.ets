/**
 * 应用入口Ability
 * 
 * 负责应用的生命周期管理和主窗口创建
 * 启动时加载Index页面，该页面包含Navigation容器
 * 
 * 需求: 10.1 - 使用Navigation组件作为根容器
 */

import { ConfigurationConstant, UIAbility } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { cloudServiceVM } from '../viewmodels/CloudServiceVM';

const HILOG_DOMAIN = 0x0000;
const TAG = '[EntryAbility]';

/**
 * EntryAbility类
 * 
 * 应用的主Ability，管理应用生命周期
 */
export default class EntryAbility extends UIAbility {
  /**
   * Ability创建时的回调
   * 
   * 配置应用的颜色模式并初始化云服务
   */
  async onCreate(): Promise<void> {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
      
      // 设置云服务的上下文
      cloudServiceVM.setContext(this.context);
      
      // 初始化云服务
      hilog.info(HILOG_DOMAIN, TAG, 'Initializing cloud service...');
      const success = await cloudServiceVM.initCloudService();
      if (success) {
        hilog.info(HILOG_DOMAIN, TAG, 'Cloud service initialized successfully');
      } else {
        hilog.error(HILOG_DOMAIN, TAG, 'Cloud service initialization failed');
      }
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to initialize. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(HILOG_DOMAIN, TAG, '%{public}s', 'Ability onCreate');
  }

  /**
   * Ability销毁时的回调
   */
  onDestroy(): void {
    hilog.info(HILOG_DOMAIN, TAG, '%{public}s', 'Ability onDestroy');
  }

  /**
   * 窗口阶段创建时的回调
   * 
   * 加载应用的主页面（Index页面）
   * Index页面包含Navigation容器，负责管理应用内的页面导航
   * 
   * @param windowStage - 窗口阶段对象
   */
  onWindowStageCreate(windowStage: window.WindowStage): void {
    // 主窗口已创建，加载应用主页面
    hilog.info(HILOG_DOMAIN, TAG, '%{public}s', 'Ability onWindowStageCreate');

    // 加载Index页面（包含Navigation容器）
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(HILOG_DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(HILOG_DOMAIN, TAG, 'Succeeded in loading the content.');
    });
  }

  /**
   * 窗口阶段销毁时的回调
   * 
   * 释放UI相关资源
   */
  onWindowStageDestroy(): void {
    // 主窗口已销毁，释放UI相关资源
    hilog.info(HILOG_DOMAIN, TAG, '%{public}s', 'Ability onWindowStageDestroy');
  }

  /**
   * Ability切换到前台时的回调
   */
  onForeground(): void {
    // Ability已切换到前台
    hilog.info(HILOG_DOMAIN, TAG, '%{public}s', 'Ability onForeground');
  }

  /**
   * Ability切换到后台时的回调
   */
  onBackground(): void {
    // Ability已切换到后台
    hilog.info(HILOG_DOMAIN, TAG, '%{public}s', 'Ability onBackground');
  }
}
