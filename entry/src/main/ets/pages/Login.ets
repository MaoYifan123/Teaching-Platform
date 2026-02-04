import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';
import { promptAction } from '@kit.ArkUI';

class LoginRequest {
  userId: string = '';
  password: string = '';
}

@Entry
@Component
struct Login {
  @State userId: string = '';
  @State password: string = '';
  @State isLoading: boolean = false;
  
  async handleLogin() {
    if (!this.userId || !this.password) {
      promptAction.showToast({ message: '请输入用户ID和密码' });
      return;
    }
    
    console.info('开始登录...');
    this.isLoading = true;
    
    try {
      let loginData = new LoginRequest();
      loginData.userId = this.userId;
      loginData.password = this.password;
      console.info('发送登录请求:', JSON.stringify(loginData));
      const response = await HttpUtil.post('/auth/login', loginData);
      console.info('收到响应:', JSON.stringify(response));
      
      if (response.success) {
        const userManager = UserManager.getInstance();
        if (response.data) {
          const userData = response.data as Record<string, Object>;
          await userManager.setCurrentUser({
            id: userData['id'] as number,
            user_id: userData['user_id'] as string,
            name: userData['name'] as string,
            role: userData['role'] as 'teacher' | 'student'
          });
        }
        
        promptAction.showToast({ message: '登录成功' });
        router.replaceUrl({ url: 'pages/Home' });
      } else {
        promptAction.showToast({ message: response.message || '登录失败' });
      }
    } catch (error) {
      console.error('登录错误:', error);
      promptAction.showToast({ message: '网络错误，请检查服务器是否启动' });
    } finally {
      this.isLoading = false;
    }
  }
  
  goToRegister() {
    router.pushUrl({ url: 'pages/Register' });
  }
  
  build() {
    Column() {
      // 头部
      Text('登录')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 60, bottom: 40 })
      
      // 表单
      Column({ space: 20 }) {
        Column() {
          Text('用户ID')
            .fontSize(14)
            .fontColor('#666')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })
          
          TextInput({ placeholder: '请输入用户ID（学号/工号）' })
            .height(45)
            .backgroundColor('#f5f5f5')
            .borderRadius(8)
            .onChange((value) => {
              this.userId = value;
            })
        }
        .width('100%')
        
        Column() {
          Text('密码')
            .fontSize(14)
            .fontColor('#666')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })
          
          TextInput({ placeholder: '请输入密码' })
            .type(InputType.Password)
            .height(45)
            .backgroundColor('#f5f5f5')
            .borderRadius(8)
            .onChange((value) => {
              this.password = value;
            })
        }
        .width('100%')
        
        Button(this.isLoading ? '登录中...' : '登录')
          .width('100%')
          .height(45)
          .fontSize(16)
          .backgroundColor('#1890ff')
          .borderRadius(8)
          .margin({ top: 20 })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleLogin();
          })
        
        Row() {
          Text('还没有账号？')
            .fontSize(14)
            .fontColor('#666')
          
          Text('立即注册')
            .fontSize(14)
            .fontColor('#1890ff')
            .onClick(() => {
              this.goToRegister();
            })
        }
        .margin({ top: 20 })
      }
      .width('85%')
      .padding(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#fff')
  }
}
