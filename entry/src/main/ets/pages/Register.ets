import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { promptAction } from '@kit.ArkUI';

class RegisterRequest {
  userId: string = '';
  name: string = '';
  password: string = '';
  role: string = '';
}

@Entry
@Component
struct Register {
  @State userId: string = '';
  @State name: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State role: string = 'student';
  @State isLoading: boolean = false;
  
  async handleRegister() {
    if (!this.userId || !this.name || !this.password) {
      promptAction.showToast({ message: '请填写完整信息' });
      return;
    }
    
    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码不一致' });
      return;
    }
    
    this.isLoading = true;
    
    try {
      let registerData = new RegisterRequest();
      registerData.userId = this.userId;
      registerData.name = this.name;
      registerData.password = this.password;
      registerData.role = this.role;
      const response = await HttpUtil.post('/auth/register', registerData);
      
      if (response.success) {
        promptAction.showToast({ message: '注册成功，请登录' });
        router.back();
      } else {
        promptAction.showToast({ message: response.message || '注册失败' });
      }
    } catch (error) {
      console.error('注册错误:', error);
      promptAction.showToast({ message: '网络错误，请检查服务器是否启动' });
    } finally {
      this.isLoading = false;
    }
  }
  
  build() {
    Column() {
      // 头部
      Row() {
        Image($r('sys.media.ohos_ic_public_arrow_left'))
          .width(24)
          .height(24)
          .onClick(() => {
            router.back();
          })
        
        Text('注册')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
      }
      .width('90%')
      .padding({ top: 20, bottom: 20 })
      
      Scroll() {
        Column({ space: 20 }) {
          // 角色选择
          Column() {
            Text('注册身份')
              .fontSize(14)
              .fontColor('#666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })
            
            Row() {
              Button(this.role === 'student' ? '✓ 学生' : '学生')
                .width('48%')
                .backgroundColor(this.role === 'student' ? '#1890ff' : '#f5f5f5')
                .fontColor(this.role === 'student' ? '#fff' : '#333')
                .onClick(() => {
                  this.role = 'student';
                })
              
              Button(this.role === 'teacher' ? '✓ 教师' : '教师')
                .width('48%')
                .backgroundColor(this.role === 'teacher' ? '#1890ff' : '#f5f5f5')
                .fontColor(this.role === 'teacher' ? '#fff' : '#333')
                .onClick(() => {
                  this.role = 'teacher';
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .width('100%')
          
          // 用户ID
          Column() {
            Text(this.role === 'student' ? '学号' : '工号')
              .fontSize(14)
              .fontColor('#666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })
            
            TextInput({ placeholder: this.role === 'student' ? '请输入学号' : '请输入工号' })
              .height(45)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value) => {
                this.userId = value;
              })
          }
          .width('100%')
          
          // 姓名
          Column() {
            Text('姓名')
              .fontSize(14)
              .fontColor('#666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })
            
            TextInput({ placeholder: '请输入真实姓名' })
              .height(45)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value) => {
                this.name = value;
              })
          }
          .width('100%')
          
          // 密码
          Column() {
            Text('密码')
              .fontSize(14)
              .fontColor('#666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })
            
            TextInput({ placeholder: '请输入密码（6位以上）' })
              .type(InputType.Password)
              .height(45)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value) => {
                this.password = value;
              })
          }
          .width('100%')
          
          // 确认密码
          Column() {
            Text('确认密码')
              .fontSize(14)
              .fontColor('#666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })
            
            TextInput({ placeholder: '请再次输入密码' })
              .type(InputType.Password)
              .height(45)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value) => {
                this.confirmPassword = value;
              })
          }
          .width('100%')
          
          Button(this.isLoading ? '注册中...' : '注册')
            .width('100%')
            .height(45)
            .fontSize(16)
            .backgroundColor('#1890ff')
            .borderRadius(8)
            .margin({ top: 20 })
            .enabled(!this.isLoading)
            .onClick(() => {
              this.handleRegister();
            })
        }
        .width('90%')
        .padding(20)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#fff')
  }
}
