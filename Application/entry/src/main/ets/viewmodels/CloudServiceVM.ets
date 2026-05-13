/**
 * 云服务视图模型
 * 
 * 负责云服务的初始化和认证
 * 按照MVVM架构，VM层负责业务逻辑和云服务初始化
 */
import { authentication } from '@kit.AccountKit';
import util from '@ohos.util';
import { hilog } from '@kit.PerformanceAnalysisKit';
import auth, { AuthUser, SignInResult } from '@hw-agconnect/auth';
import { cloudCommon } from '@kit.CloudFoundationKit';
import { request } from '@kit.BasicServicesKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { buffer } from '@kit.ArkTS';

const TAG = '[CloudServiceVM]';
const HILOG_DOMAIN = 0x0000;

/**
 * CloudServiceVM类
 * 
 * 封装云服务初始化和认证的业务逻辑
 */
class CloudServiceVM {
  /**
   * 云服务是否已初始化
   */
  private isInitialized: boolean = false;
  
  /**
   * 应用上下文
   */
  private context: common.UIAbilityContext | null = null;
  
  /**
   * 设置应用上下文
   * 
   * @param context - 应用上下文
   */
  setContext(context: common.UIAbilityContext): void {
    this.context = context;
  }
  
  /**
   * 初始化云服务
   * 
   * 包括云认证和云环境初始化
   */
  async initCloudService(): Promise<boolean> {
    if (this.isInitialized) {
      hilog.info(HILOG_DOMAIN, TAG, 'Cloud service already initialized');
      return true;
    }
    
    if (!this.context) {
      hilog.error(HILOG_DOMAIN, TAG, 'Context is null, cannot initialize cloud service');
      return false;
    }
    
    try {
      hilog.info(HILOG_DOMAIN, TAG, 'Initializing cloud service...');
      
      // 1. 初始化 auth
      await this.initAuth();
      
      // 2. 初始化云认证
      await this.cloudAuth();
      
      // 3. 初始化云环境
      await this.initCloudEnvironment();
      
      this.isInitialized = true;
      hilog.info(HILOG_DOMAIN, TAG, 'Cloud service initialized successfully');
      return true;
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to initialize cloud service: %{public}s', JSON.stringify(err));
      return false;
    }
  }
  
  /**
   * 初始化 auth
   * 
   * 读取 agconnect-services.json 并初始化认证服务
   */
  private async initAuth(): Promise<void> {
    try {
      if (!this.context) {
        hilog.error(HILOG_DOMAIN, TAG, 'Context is null');
        throw new Error('Context is null');
      }
      
      // 读取 AGC 配置文件
      const file = this.context.resourceManager.getRawFileContentSync('agconnect-services.json');
      const json: string = buffer.from(file.buffer).toString();
      
      // 初始化认证服务
      auth.init(this.context, json);
      hilog.info(HILOG_DOMAIN, TAG, 'Auth initialized');
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, 'Failed to init auth: %{public}s', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }
  
  /**
   * 云认证
   * 
   * 执行华为账号登录和云认证
   */
  private async cloudAuth(): Promise<void> {
    try {
      // 获取当前用户
      let user: AuthUser | null = await auth.getCurrentUser();
      hilog.info(HILOG_DOMAIN, TAG, 'Current AGC user: %{public}s', user ? user.getUid() : 'null');
      
      // 如果用户未登录，执行华为账号登录
      if (!user) {
        const signInResult: SignInResult = await auth.signIn({
          autoCreateUser: true, // 开启自动创建用户功能
          'credentialInfo': {
            'kind': 'hwid' // 指定华为账号认证方式
          }
        });
        user = signInResult.getUser();
        hilog.info(HILOG_DOMAIN, TAG, 'AGC auth sign-in success, uid: %{public}s, provider: %{public}s',
          user.getUid(), user.getProviderId());
      } else {
        hilog.info(HILOG_DOMAIN, TAG, 'AGC user already signed in, uid: %{public}s, provider: %{public}s',
          user.getUid(), user.getProviderId());
      }

      if (!user) {
        throw new Error('AGC auth sign-in finished without user');
      }
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, '云认证失败: %{public}s', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }
  
  /**
   * 初始化云环境
   * 
   * 配置云数据库、云函数和云存储
   */
  private async initCloudEnvironment(): Promise<void> {
    try {
      const currentUser = await auth.getCurrentUser();
      if (!currentUser) {
        throw new Error('AGC auth user is null before cloud init');
      }

      // 获取认证提供者
      let authProvider = auth.getAuthProvider();
      
      // 初始化云环境
      await cloudCommon.init({
        region: cloudCommon.CloudRegion.CHINA, // 数据存储地址
        authProvider: authProvider, // 认证提供者
        functionOptions: { timeout: 10 * 1000 }, // 云函数初始化设置
        storageOptions: {
          mode: request.agent.Mode.BACKGROUND,
          network: request.agent.Network.ANY
        }, // 云存储初始化设置
        databaseOptions: { schema: "schema.json" } // 云数据库初始化设置
      });
      
      hilog.info(HILOG_DOMAIN, TAG, '云环境初始化成功');
    } catch (err) {
      hilog.error(HILOG_DOMAIN, TAG, '云环境初始化失败: %{public}s', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }
  
  /**
   * 静默登录
   * 
   * 获取华为账号的openID等信息
   * @returns openID或undefined
   */
  async silentLogin(): Promise<string | undefined> {
    try {
      // 先初始化云服务
      await this.initCloudService();
      
      const loginRequest = new authentication.HuaweiIDProvider().createLoginWithHuaweiIDRequest();
      loginRequest.forceLogin = false;
      loginRequest.state = util.generateRandomUUID();
      
      const controller = new authentication.AuthenticationController();
      const response = await controller.executeRequest(loginRequest);
      
      const loginWithHuaweiIDResponse = response as authentication.LoginWithHuaweiIDResponse;
      const state = loginWithHuaweiIDResponse.state;
      
      if (state && loginRequest.state !== state) {
        hilog.error(HILOG_DOMAIN, TAG, 'State mismatch');
        return undefined;
      }
      
      const loginWithHuaweiIDCredential = loginWithHuaweiIDResponse.data!;
      const openID = loginWithHuaweiIDCredential.openID;
      
      hilog.info(HILOG_DOMAIN, TAG, 'Silent login success, openID: %{public}s', openID);
      return openID;
    } catch (error) {
      const err = error as BusinessError;
      hilog.error(HILOG_DOMAIN, TAG, 'Silent login failed: %{public}s', JSON.stringify(err));
      return undefined;
    }
  }
}

/**
 * 导出CloudServiceVM单例
 */
export const cloudServiceVM = new CloudServiceVM();
