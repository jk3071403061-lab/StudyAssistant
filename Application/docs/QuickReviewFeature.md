# 快速复习功能 - 层叠卡片滑动模式

## 📖 功能概述

基于华为开发者文档的**推荐岗位-层叠卡片滑动切换动效**案例，为AI学习助手应用实现了一个创新的快速复习模式。

**参考文档**: [华为开发者 - 层叠卡片滑动切换动效](https://developer.huawei.com/consumer/cn/doc/architecture-guides/position_sliding_window-0000002391546225)

---

## ✨ 功能特点

### 1. **层叠卡片展示**
- 最多同时显示3张卡片
- 卡片层叠排列，营造深度感
- 每张卡片有不同的缩放、偏移和透明度

### 2. **滑动交互**
- **向右滑动**: 标记为"已掌握"（绿色）
- **向左滑动**: 标记为"还需复习"（橙色）
- **点击卡片**: 查看答案/返回问题
- **滑动阈值**: 超过100px触发滑走动画

### 3. **按钮操作**
- **✕ 还需复习**: 标记当前卡片需要继续复习
- **👁 查看答案**: 翻转卡片显示答案
- **✓ 已掌握**: 标记当前卡片已掌握

### 4. **进度追踪**
- 实时显示复习进度（已复习/总数）
- 统计已掌握数量
- 完成后显示掌握率

### 5. **完成统计**
- 总复习数
- 已掌握数
- 掌握率百分比
- 支持"再来一轮"重新复习

---

## 🎯 使用场景

### 场景1: 每日快速复习
用户每天打开应用，点击"快速复习"按钮，快速浏览待复习的卡片，通过滑动快速标记掌握情况。

### 场景2: 考前突击
考试前快速过一遍所有卡片，重点标记未掌握的内容。

### 场景3: 碎片时间学习
在地铁、公交等碎片时间，通过滑动卡片的方式轻松复习。

---

## 🏗️ 技术实现

### 核心技术栈

1. **Stack组件**: 实现卡片层叠布局
2. **PanGesture**: 实现滑动手势识别
3. **animateTo**: 实现流畅的滑动动画
4. **状态管理V2**: 使用@ObservedV2和@Trace实现响应式更新

### 关键代码片段

#### 1. 卡片显示参数接口
```typescript
interface CardDisplayParams {
  card: MemoryCard;        // 卡片数据
  scale: number;           // 缩放比例 (0-1)
  offsetX: number;         // 水平偏移
  offsetY: number;         // 垂直偏移
  opacity: number;         // 透明度 (0-1)
  zIndex: number;          // 层级
  rotation: number;        // 旋转角度
}
```

#### 2. 层叠布局实现
```typescript
Stack({ alignContent: Alignment.Center }) {
  ForEach(this.cardParams.slice().reverse(), (params: CardDisplayParams) => {
    this.CardItem(params, isTopCard);
  })
}
```

#### 3. 滑动手势处理
```typescript
.gesture(
  PanGesture()
    .onActionUpdate((event: GestureEvent) => {
      this.dragOffsetX = event.offsetX;
      this.dragRotation = event.offsetX / 10;
    })
    .onActionEnd((event: GestureEvent) => {
      this.handleSwipeEnd(event.offsetX);
    })
)
```

#### 4. 滑走动画
```typescript
animateTo({
  duration: 300,
  curve: Curve.EaseOut
}, () => {
  this.dragOffsetX = targetX;
  this.dragRotation = targetRotation;
});
```

---

## 📱 用户界面

### 顶部进度条
```
[已复习数 / 总数]              [已掌握: X]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### 卡片区域
```
┌─────────────────────────┐
│                         │  ← 第3张卡片（最小、最透明）
│  ┌───────────────────┐  │
│  │                   │  │  ← 第2张卡片（中等大小）
│  │  ┌─────────────┐  │  │
│  │  │   问题内容   │  │  │  ← 第1张卡片（最大、最前）
│  │  │             │  │  │
│  │  │   [图片]     │  │  │
│  │  │             │  │  │
│  │  │ 点击查看答案  │  │  │
│  │  └─────────────┘  │  │
│  └───────────────────┘  │
└─────────────────────────┘
```

### 底部操作按钮
```
    ✕              👁              ✓
 还需复习        查看答案         已掌握
```

---

## 🎨 视觉设计

### 颜色方案
- **主色调**: #007AFF (iOS蓝)
- **成功色**: #34C759 (绿色 - 已掌握)
- **警告色**: #FF9500 (橙色 - 需复习)
- **危险色**: #FF3B30 (红色 - 删除)
- **背景色**: #F2F2F7 (浅灰)

### 动画参数
- **滑动动画时长**: 300ms
- **回弹动画时长**: 200ms
- **动画曲线**: Curve.EaseOut
- **滑动阈值**: 100px
- **旋转系数**: offsetX / 10

### 卡片层叠效果
```typescript
// 第1张卡片（顶部）
scale: 1.0
offsetY: 0
opacity: 1.0
zIndex: 3

// 第2张卡片
scale: 0.95
offsetY: 10
opacity: 0.8
zIndex: 2

// 第3张卡片
scale: 0.90
offsetY: 20
opacity: 0.6
zIndex: 1
```

---

## 🔧 配置参数

### 可调整参数

```typescript
// QuickReviewPage.ets

// 最大显示卡片数量
private readonly MAX_VISIBLE_CARDS: number = 3;

// 滑动阈值（px）
private readonly SWIPE_THRESHOLD: number = 100;

// 卡片缩放步进
const SCALE_STEP = 0.05;

// 卡片偏移步进
const OFFSET_STEP = 10;

// 透明度步进
const OPACITY_STEP = 0.2;
```

---

## 📊 数据流程

### 1. 初始化流程
```
加载卡片数据
  ↓
筛选待复习卡片
  ↓
初始化显示参数
  ↓
渲染层叠卡片
```

### 2. 滑动流程
```
用户滑动卡片
  ↓
更新拖动偏移和旋转
  ↓
判断是否超过阈值
  ↓
是: 执行滑走动画 → 更新复习状态 → 移动到下一张
否: 执行回弹动画
```

### 3. 按钮操作流程
```
用户点击按钮
  ↓
执行滑走动画
  ↓
更新复习状态
  ↓
移动到下一张卡片
  ↓
更新显示参数
```

---

## 🚀 入口位置

### 1. 首页悬浮按钮
在HomePage的右下角有一个橙色的"⚡ 快速复习"悬浮按钮。

```typescript
// HomePage.ets
Button() {
  Column({ space: 2 }) {
    Text('⚡').fontSize(20)
    Text('快速复习').fontSize(10)
  }
}
.onClick(() => {
  NavigationManager.navigateToQuickReview();
})
```

### 2. 未来可扩展入口
- 个人中心的"今日复习"卡片
- 卡片列表页的顶部快捷入口
- 桌面小组件的"开始复习"按钮

---

## 🎯 与原有功能的对比

| 功能 | 卡片详情页 (CardDetailPage) | 快速复习页 (QuickReviewPage) |
|------|---------------------------|------------------------------|
| **交互方式** | 点击翻转 | 滑动切换 |
| **复习模式** | 单卡片深度学习 | 批量快速复习 |
| **操作效率** | 较慢（需要点击多次） | 快速（滑动即可） |
| **适用场景** | 首次学习、深度记忆 | 快速复习、考前突击 |
| **视觉效果** | 单卡片翻转 | 层叠卡片滑动 |
| **进度追踪** | 无 | 有（实时显示） |

---

## 📈 性能优化

### 1. 懒加载
只渲染可见的3张卡片，不渲染所有卡片。

### 2. 动画优化
使用animateTo而不是setInterval，利用系统优化的动画引擎。

### 3. 状态管理
使用@Trace装饰器，只在必要时触发UI更新。

### 4. 图片缓存
使用Map记录图片加载失败状态，避免重复加载。

---

## 🐛 已知问题与解决方案

### 问题1: 快速滑动时卡片闪烁
**原因**: 动画执行期间状态更新过快
**解决**: 添加isAnimating标志，动画期间禁止操作

### 问题2: 图片加载失败
**原因**: 图片路径无效或网络问题
**解决**: 使用imageErrorMap记录失败状态，显示占位图标

### 问题3: 滑动不流畅
**原因**: 动画曲线不合适
**解决**: 使用Curve.EaseOut曲线，提供更自然的动画效果

---

## 🔮 未来扩展方向

### 1. 自定义滑动方向
- 向上滑动: 收藏卡片
- 向下滑动: 跳过卡片

### 2. 语音朗读
- 自动朗读问题和答案
- 支持多语言

### 3. 学习统计
- 记录每张卡片的复习次数
- 生成学习曲线图

### 4. 社交分享
- 分享复习成果到社交平台
- 与好友PK复习进度

### 5. AI推荐
- 根据掌握情况智能推荐复习顺序
- 优先推荐易忘记的卡片

---

## 📚 相关文档

1. [华为开发者 - 层叠卡片滑动切换动效](https://developer.huawei.com/consumer/cn/doc/architecture-guides/position_sliding_window-0000002391546225)
2. [HarmonyOS - Stack组件](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-container-stack)
3. [HarmonyOS - PanGesture](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-gestures-pangesture)
4. [HarmonyOS - animateTo](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/arkts-apis-uicontext-uicontext#animateto)

---

## 🎉 总结

快速复习功能成功将华为开发者文档中的**求职招聘类应用的层叠卡片滑动效果**应用到了教育学习场景，实现了：

✅ 流畅的滑动交互体验
✅ 直观的视觉反馈
✅ 高效的复习模式
✅ 完整的进度追踪
✅ 优秀的性能表现

这个功能不仅提升了用户体验，还展示了HarmonyOS强大的UI能力和动画系统！
