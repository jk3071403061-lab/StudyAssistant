/**
 * 卡片编辑页面
 * 
 * 功能说明：
 * - 提供编辑现有记忆卡片的表单界面
 * - 预填充当前卡片的问题文本、答案文本和图片
 * - 支持修改问题文本、答案文本
 * - 支持更换或移除图片
 * - 实时验证用户输入
 * - 显示验证错误信息
 * - 提交表单更新卡片
 * 
 * 需求: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8, 4.9, 4.10, 4.11, 8.7, 8.8, 8.9, 9.3, 9.4, 15.8, 15.9
 */

import { CardFormViewModel } from '../viewmodels/CardFormViewModel';
import { NavigationManager } from '../infrastructure/NavigationManager';

/**
 * 卡片编辑页面构建器
 * 
 * 导出给Index.ets的navDestinationBuilder使用
 */
@Builder
export function CardEditPageBuilder() {
  CardEditPage();
}

/**
 * 卡片编辑页面组件
 * 
 * 使用NavDestination作为Navigation容器中的页面
 * 使用@Local装饰器管理CardFormViewModel实例
 * 
 * Bug修复: 从NavDestinationContext获取cardId参数，与CardDetailPage保持一致
 * 原先使用@Param装饰器接收参数，但与Navigation的参数传递机制不兼容
 */
@Entry
@ComponentV2
struct CardEditPage {
  /**
   * 卡片表单视图模型
   * 使用@Local装饰器创建本地状态实例
   */
  @Local viewModel: CardFormViewModel = new CardFormViewModel();
  
  /**
   * 页面构建方法
   */
  build() {
    NavDestination() {
      Column() {
        // 标题栏
        this.TitleBar();
        
        // 表单内容区域（可滚动）
        Scroll() {
          Column({ space: 20 }) {
            // 问题输入区域
            this.QuestionInput();
            
            // 答案输入区域
            this.AnswerInput();
            
            // 图片选择区域
            this.ImageSection();
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20, bottom: 20 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
        
        // 底部按钮区域
        this.BottomButtons();
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')
    }
    .title('编辑卡片')
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      // 从导航参数中获取cardId
      const params = context.pathInfo.param as Record<string, Object>;
      let cardId = '';
      if (params && params['cardId']) {
        cardId = params['cardId'] as string;
      }
      
      // 初始化编辑模式，加载卡片数据
      this.viewModel.initializeForEdit(cardId);
    })
  }
  
  /**
   * 标题栏组件
   */
  @Builder
  TitleBar() {
    Row() {
      // 取消按钮
      Button('取消')
        .fontSize(16)
        .fontColor('#007AFF')
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          // 返回上一页（详情页）
          NavigationManager.goBack();
        })
      
      Blank()
      
      // 标题
      Text('编辑卡片')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
      
      Blank()
      
      // 占位，保持标题居中
      Text('取消')
        .fontSize(16)
        .fontColor(Color.Transparent)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
  }
  
  /**
   * 问题输入区域组件
   */
  @Builder
  QuestionInput() {
    Column({ space: 8 }) {
      // 标签
      Text('问题')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
      
      // 输入框
      TextInput({ placeholder: '请输入问题内容', text: this.viewModel.questionText })
        .fontSize(16)
        .fontColor('#333333')
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
        .padding(12)
        .onChange((value: string) => {
          // 更新问题文本
          this.viewModel.questionText = value;
          // 实时验证
          this.viewModel.validateQuestion();
        })
      
      // 错误信息
      if (this.viewModel.questionError.length > 0) {
        Text(this.viewModel.questionError)
          .fontSize(14)
          .fontColor('#FF3B30')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
  
  /**
   * 答案输入区域组件
   */
  @Builder
  AnswerInput() {
    Column({ space: 8 }) {
      // 标签
      Text('答案')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
      
      // 多行文本输入框
      TextArea({ placeholder: '请输入答案内容', text: this.viewModel.answerText })
        .fontSize(16)
        .fontColor('#333333')
        .backgroundColor('#FFFFFF')
        .borderRadius(8)
        .padding(12)
        .height(120)
        .onChange((value: string) => {
          // 更新答案文本
          this.viewModel.answerText = value;
          // 实时验证
          this.viewModel.validateAnswer();
        })
      
      // 错误信息
      if (this.viewModel.answerError.length > 0) {
        Text(this.viewModel.answerError)
          .fontSize(14)
          .fontColor('#FF3B30')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
  
  /**
   * 图片选择区域组件
   */
  @Builder
  ImageSection() {
    Column({ space: 8 }) {
      // 标签
      Text('图片（可选）')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
      
      // 图片预览或选择按钮
      if (this.viewModel.imageUri.length > 0) {
        // 已选择图片：显示预览和移除按钮
        this.ImagePreview();
      } else {
        // 未选择图片：显示选择按钮
        this.ImageSelectButton();
      }
      
      // 错误信息
      if (this.viewModel.imageError.length > 0) {
        Text(this.viewModel.imageError)
          .fontSize(14)
          .fontColor('#FF3B30')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
  
  /**
   * 图片选择按钮组件
   */
  @Builder
  ImageSelectButton() {
    Button('选择图片')
      .fontSize(16)
      .fontColor('#007AFF')
      .backgroundColor('#F0F0F0')
      .borderRadius(8)
      .width('100%')
      .height(48)
      .onClick(() => {
        // 调用图片选择方法
        this.viewModel.selectImage();
      })
  }
  
  /**
   * 图片预览组件
   */
  @Builder
  ImagePreview() {
    Column({ space: 12 }) {
      // 图片预览
      Image(this.viewModel.imageUri)
        .width('100%')
        .height(200)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .backgroundColor('#F0F0F0')
      
      // 移除图片按钮
      Button('移除图片')
        .fontSize(16)
        .fontColor('#FF3B30')
        .backgroundColor('#FFF0F0')
        .borderRadius(8)
        .width('100%')
        .height(44)
        .onClick(() => {
          // 移除图片
          this.viewModel.removeImage();
        })
    }
    .width('100%')
  }
  
  /**
   * 底部按钮区域组件
   */
  @Builder
  BottomButtons() {
    Row({ space: 12 }) {
      // 取消按钮
      Button('取消')
        .fontSize(16)
        .fontColor('#333333')
        .backgroundColor('#F0F0F0')
        .borderRadius(8)
        .layoutWeight(1)
        .height(48)
        .onClick(() => {
          // 返回上一页（详情页）
          NavigationManager.goBack();
        })
      
      // 保存按钮
      Button('保存')
        .fontSize(16)
        .fontColor('#FFFFFF')
        .backgroundColor(this.viewModel.isSubmitting ? '#CCCCCC' : '#007AFF')
        .borderRadius(8)
        .layoutWeight(1)
        .height(48)
        .enabled(!this.viewModel.isSubmitting)
        .onClick(() => {
          // 提交表单
          this.viewModel.submitForm();
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#FFFFFF')
    .shadow({
      radius: 8,
      color: '#1F000000',
      offsetX: 0,
      offsetY: -2
    })
  }
}
