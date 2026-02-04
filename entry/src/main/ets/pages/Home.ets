import { router } from '@kit.ArkUI';
import { UserManager } from '../utils/UserManager';

@Entry
@Component
struct Home {
  @State currentTab: number = 0;
  private userManager: UserManager = UserManager.getInstance();
  
  build() {
    Column() {
      // 头部
      Row() {
        Text('教育平台')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        
        Blank()
        
        Row() {
          Text(this.userManager.getCurrentUser()?.name || '')
            .fontSize(14)
            .fontColor('#666')
            .margin({ right: 8 })
          
          Text(this.userManager.isTeacher() ? '教师' : '学生')
            .fontSize(12)
            .fontColor('#fff')
            .backgroundColor('#1890ff')
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(4)
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#fff')
      .shadow({ radius: 2, color: '#0000001a', offsetY: 2 })
      
      // 功能区域
      Scroll() {
        Column({ space: 12 }) {
          // 聊天模块
          Row() {
            Column() {
              Text('💬')
                .fontSize(40)
              
              Text('聊天')
                .fontSize(14)
                .margin({ top: 8 })
            }
            .layoutWeight(1)
            .padding(20)
            .backgroundColor('#fff')
            .borderRadius(12)
            .onClick(() => {
              router.pushUrl({ url: 'pages/ChatList' });
            })
            
            Column() {
              Text('👥')
                .fontSize(40)
              
              Text('班级')
                .fontSize(14)
                .margin({ top: 8 })
            }
            .layoutWeight(1)
            .padding(20)
            .backgroundColor('#fff')
            .borderRadius(12)
            .margin({ left: 12 })
            .onClick(() => {
              router.pushUrl({ url: 'pages/ClassList' });
            })
          }
          .width('100%')
          
          // 作业模块
          Column() {
            Row() {
              Text('✏️')
                .fontSize(24)
              
              Text(this.userManager.isTeacher() ? '作业管理' : '我的作业')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .margin({ left: 12 })
              
              Blank()
              
              Image($r('sys.media.ohos_ic_public_arrow_right'))
                .width(20)
                .height(20)
                .fillColor('#999')
            }
            .width('100%')
            .padding(16)
          }
          .width('100%')
          .backgroundColor('#fff')
          .borderRadius(12)
          .onClick(() => {
            router.pushUrl({ url: 'pages/AssignmentList' });
          })
          
          // 优秀作业
          Column() {
            Row() {
              Text('⭐')
                .fontSize(24)
              
              Text('优秀作业')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .margin({ left: 12 })
              
              Blank()
              
              Image($r('sys.media.ohos_ic_public_arrow_right'))
                .width(20)
                .height(20)
                .fillColor('#999')
            }
            .width('100%')
            .padding(16)
          }
          .width('100%')
          .backgroundColor('#fff')
          .borderRadius(12)
          .onClick(() => {
            router.pushUrl({ url: 'pages/ExcellentWorks' });
          })
          
          // 退出登录
          Button('退出登录')
            .width('100%')
            .height(45)
            .fontSize(16)
            .backgroundColor('#ff4d4f')
            .borderRadius(8)
            .margin({ top: 20 })
            .onClick(async () => {
              await this.userManager.logout();
              router.replaceUrl({ url: 'pages/Login' });
            })
        }
        .padding(16)
      }
      .layoutWeight(1)
      .backgroundColor('#f5f5f5')
    }
    .width('100%')
    .height('100%')
  }
}
