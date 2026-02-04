import { router } from '@kit.ArkUI';
import { UserManager } from '../utils/UserManager';

@Entry
@Component
struct IndexPage {
  aboutToAppear() {
    // 检查是否已登录
    setTimeout(() => {
      const userManager = UserManager.getInstance();
      if (userManager.isLoggedIn()) {
        router.replaceUrl({ url: 'pages/Home' });
      } else {
        router.replaceUrl({ url: 'pages/Login' });
      }
    }, 1000);
  }

  build() {
    Column() {
      Image($r('app.media.layered_image'))
        .width(120)
        .height(120)
        .margin({ bottom: 20 })
      
      Text('教育平台')
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1890ff')
      
      Text('Education Platform')
        .fontSize(16)
        .fontColor('#666')
        .margin({ top: 10 })
      
      LoadingProgress()
        .color('#1890ff')
        .width(40)
        .height(40)
        .margin({ top: 40 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#f5f5f5')
  }
}
