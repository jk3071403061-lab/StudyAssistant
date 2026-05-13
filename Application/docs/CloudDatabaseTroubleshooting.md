# 云数据库查询不到数据 - 排查指南

## 问题描述

AGC 控制台中可以看到数据，但应用查询不到数据。

## 快速诊断

### 步骤1：使用诊断工具

1. 修改 `EntryAbility.ets` 启动诊断页面：
   ```typescript
   windowStage.loadContent('pages/CloudDiagnosticPage', (err) => {
   ```

2. 运行应用，点击"开始诊断"按钮

3. 查看诊断结果，找出问题所在

### 步骤2：检查日志

在 DevEco Studio 的 Log 窗口中搜索以下关键词：

- `EntryAbility` - 查看应用启动日志
- `CloudServiceVM` - 查看云服务初始化日志
- `CardModel` - 查看数据库操作日志
- `error` 或 `failed` - 查看错误信息

## 常见问题和解决方案

### 问题1：云服务未初始化

**症状**：
- 日志中没有 "Cloud service initialized successfully"
- 查询时报错 "Cloud service not initialized"

**解决方案**：
1. 确保 `EntryAbility.ets` 中调用了云服务初始化：
   ```typescript
   cloudServiceVM.setContext(this.context);
   await cloudServiceVM.initCloudService();
   ```

2. 检查 `agconnect-services.json` 文件是否存在于 `AppScope/resources/rawfile/`

3. 检查 Bundle Name 是否与 AGC 应用一致

### 问题2：用户未登录

**症状**：
- 日志显示 "用户未登录"
- 查询返回空数组

**解决方案**：
1. 确保手机已登录华为账号
2. 检查应用是否有网络权限
3. 检查 Client ID 是否正确配置在 `module.json5` 中

### 问题3：权限不足

**症状**：
- 日志显示 "Permission denied"
- 查询时报权限错误

**解决方案**：
1. 登录 AGC 控制台
2. 进入"构建 > 云数据库"
3. 选择 "default" 存储区
4. 点击 "MemoryCard" 对象类型
5. 检查"权限"标签页的配置：
   - World 角色：应该有 Read 权限
   - Authenticated 角色：应该有 Read, Upsert, Delete 权限
   - Creator 角色：应该有 Read, Upsert, Delete 权限
   - Administrator 角色：应该有 Read, Upsert, Delete 权限

### 问题4：存储区名称不匹配

**症状**：
- 查询成功但返回空数组
- AGC 控制台中数据在其他存储区

**解决方案**：
1. 检查 AGC 控制台中数据在哪个存储区
2. 修改代码中的存储区名称：
   ```typescript
   // CardModel.ets
   database = cloudDatabase.zone('你的存储区名称');
   ```

### 问题5：对象类型名称不匹配

**症状**：
- 查询时报错 "Object type not found"

**解决方案**：
1. 检查 `MemoryCardCloud.ets` 中的对象类型名称：
   ```typescript
   getObjectTypeName(): string {
     return 'MemoryCard'; // 必须与 AGC 中的对象类型名称一致
   }
   ```

2. 检查 AGC 控制台中的对象类型名称是否为 "MemoryCard"

### 问题6：schema.json 未加载

**症状**：
- 日志显示 "Failed to load schema"
- 查询时报错

**解决方案**：
1. 确保 `schema.json` 文件存在于 `AppScope/resources/rawfile/`
2. 检查文件内容是否正确
3. 重新构建并运行应用

### 问题7：网络问题

**症状**：
- 查询超时
- 日志显示网络错误

**解决方案**：
1. 检查手机网络连接
2. 尝试切换网络（WiFi/移动数据）
3. 检查防火墙设置
4. 确认华为云服务在当前地区可用

## 详细排查步骤

### 1. 检查应用配置

```bash
# 检查以下文件是否存在且配置正确
Application/AppScope/resources/rawfile/agconnect-services.json
Application/AppScope/resources/rawfile/schema.json
Application/entry/src/main/module.json5 (Client ID)
```

### 2. 检查云服务初始化

在 `EntryAbility.ets` 中添加详细日志：

```typescript
async onCreate(): Promise<void> {
  hilog.info(HILOG_DOMAIN, TAG, '=== 开始初始化 ===');
  
  cloudServiceVM.setContext(this.context);
  hilog.info(HILOG_DOMAIN, TAG, 'Context 已设置');
  
  const success = await cloudServiceVM.initCloudService();
  hilog.info(HILOG_DOMAIN, TAG, '云服务初始化结果: %{public}s', success ? '成功' : '失败');
  
  hilog.info(HILOG_DOMAIN, TAG, '=== 初始化完成 ===');
}
```

### 3. 检查数据库查询

在 `CardModel.ets` 中添加详细日志：

```typescript
async queryAllCards(): Promise<MemoryCardCloud[]> {
  hilog.info(HILOG_DOMAIN, TAG, '=== 开始查询 ===');
  
  try {
    hilog.info(HILOG_DOMAIN, TAG, '创建查询对象...');
    const query = new cloudDatabase.DatabaseQuery(MemoryCardCloud);
    
    hilog.info(HILOG_DOMAIN, TAG, '设置排序...');
    query.orderByDesc('createdAt');
    
    hilog.info(HILOG_DOMAIN, TAG, '执行查询...');
    const resultArray = await this.database.query(query);
    
    hilog.info(HILOG_DOMAIN, TAG, '查询完成，结果数量: %{public}d', resultArray?.length || 0);
    
    if (resultArray && resultArray.length > 0) {
      hilog.info(HILOG_DOMAIN, TAG, '第一条数据: %{public}s', JSON.stringify(resultArray[0]));
    }
    
    return resultArray as MemoryCardCloud[];
  } catch (err) {
    hilog.error(HILOG_DOMAIN, TAG, '查询失败: %{public}s', JSON.stringify(err));
    return [];
  }
}
```

### 4. 验证 AGC 配置

1. 登录 [AGC 控制台](https://developer.huawei.com/consumer/cn/service/josp/agc/index.html)
2. 进入你的项目
3. 检查以下配置：
   - 应用包名是否与代码中的 Bundle Name 一致
   - 云数据库是否已启用
   - 对象类型 "MemoryCard" 是否存在
   - 存储区 "default" 是否存在
   - 数据是否在 "default" 存储区中
   - 权限配置是否正确

### 5. 测试直接查询

创建一个简单的测试页面：

```typescript
@Entry
@ComponentV2
struct SimpleTestPage {
  @Local result: string = '';
  
  build() {
    Column({ space: 20 }) {
      Button('测试查询')
        .onClick(async () => {
          try {
            const database = cloudDatabase.zone('default');
            const query = new cloudDatabase.DatabaseQuery(MemoryCardCloud);
            const cards = await database.query(query);
            this.result = `查询到 ${cards?.length || 0} 条数据`;
          } catch (err) {
            this.result = '查询失败: ' + JSON.stringify(err);
          }
        })
      
      Text(this.result)
    }
  }
}
```

## 检查清单

在排查问题时，请逐项检查：

- [ ] 应用已手动签名
- [ ] 使用真机测试（不是模拟器）
- [ ] 手机已登录华为账号
- [ ] 手机网络连接正常
- [ ] `agconnect-services.json` 文件存在且正确
- [ ] `schema.json` 文件存在且正确
- [ ] Bundle Name 与 AGC 应用一致
- [ ] Client ID 已配置在 `module.json5`
- [ ] 公钥指纹已配置在 AGC
- [ ] 云数据库已启用
- [ ] 对象类型 "MemoryCard" 存在
- [ ] 存储区 "default" 存在
- [ ] 数据在 "default" 存储区中
- [ ] 权限配置正确
- [ ] 云服务已在 EntryAbility 中初始化
- [ ] 日志中显示 "Cloud service initialized successfully"
- [ ] 日志中显示 "用户已登录"

## 获取帮助

如果以上方法都无法解决问题：

1. 运行诊断工具并保存完整的诊断结果
2. 导出 DevEco Studio 的完整日志
3. 截图 AGC 控制台的配置页面
4. 提供以下信息：
   - 鸿蒙系统版本
   - DevEco Studio 版本
   - 应用 Bundle Name
   - 错误信息和日志

## 常见错误代码

| 错误代码 | 含义 | 解决方案 |
|---------|------|---------|
| 1001 | 网络错误 | 检查网络连接 |
| 1002 | 认证失败 | 检查用户登录状态 |
| 1003 | 权限不足 | 检查 AGC 权限配置 |
| 1004 | 对象类型不存在 | 检查对象类型名称 |
| 1005 | 存储区不存在 | 检查存储区名称 |
| 1006 | Schema 加载失败 | 检查 schema.json 文件 |

## 成功的日志示例

当一切正常时，你应该看到类似的日志：

```
[EntryAbility] Initializing cloud service...
[CloudServiceVM] Initializing cloud service...
[CloudServiceVM] Auth initialized
[CloudServiceVM] 云认证当前用户: {...}
[CloudServiceVM] 用户已登录
[CloudServiceVM] 云环境初始化成功
[CloudServiceVM] Cloud service initialized successfully
[EntryAbility] Cloud service initialized successfully
[CardModel] Query all cards success, count: 5
[CloudDBTestPageNew] Got 5 cards
```

祝你成功解决问题！🎉
