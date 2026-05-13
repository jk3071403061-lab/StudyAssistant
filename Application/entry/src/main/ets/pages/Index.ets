/**
 * 应用入口页面
 * 
 * 使用Navigation组件作为根容器，管理应用内的页面导航
 * 首页使用HomePage（包含底部Tab导航）
 */

import { NavigationManager } from '../infrastructure/NavigationManager';
import { HomePageBuilder } from './HomePage';
import { CardDetailPageBuilder } from './CardDetailPage';
import { CardCreatePageBuilder } from './CardCreatePage';
import { CardEditPageBuilder } from './CardEditPage';
import { QuickReviewPageBuilder } from './QuickReviewPage';
import { AITutorPageBuilder } from '../modules/ai-tutor/AITutorPage';

@Entry
@ComponentV2
struct Index {
  /**
   * Navigation路径栈
   * 用于管理页面导航历史
   */
  private navPathStack: NavPathStack = new NavPathStack();
  
  /**
   * 页面即将显示时的生命周期回调
   */
  aboutToAppear(): void {
    // 初始化NavigationManager
    NavigationManager.initialize(this.navPathStack);
    
    // 导航到首页（包含底部Tab导航）
    NavigationManager.navigateToHome();
  }
  
  /**
   * 页面构建方法
   */
  build() {
    Navigation(this.navPathStack) {
      // Navigation容器会根据路由自动加载对应的NavDestination页面
    }
    .mode(NavigationMode.Stack)
    .navDestination(this.navDestinationBuilder)
    .hideTitleBar(true) // 隐藏默认标题栏，使用自定义标题
  }
  
  /**
   * NavDestination构建器
   * 根据路由名称返回对应的页面组件
   * 
   * @param name - 页面路由名称
   * @param param - 页面参数（由各页面自行处理）
   */
  @Builder
  navDestinationBuilder(name: string, param: Object) {
    if (name === 'HomePage') {
      HomePageBuilder();
    } else if (name === 'CardDetailPage') {
      CardDetailPageBuilder();
    } else if (name === 'CardCreatePage') {
      CardCreatePageBuilder();
    } else if (name === 'CardEditPage') {
      CardEditPageBuilder();
    } else if (name === 'QuickReviewPage') {
      QuickReviewPageBuilder();
    } else if (name === 'AITutorPage') {
      AITutorPageBuilder(this.getCardIdFromParam(param));
    }
    // param参数由各页面通过getParams()方法获取
  }

  private getCardIdFromParam(param: Object): string {
    const routeParams = param as Record<string, Object>;
    if (routeParams && routeParams['cardId']) {
      return routeParams['cardId'] as string;
    }
    return '';
  }
}
