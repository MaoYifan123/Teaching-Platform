import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';

interface Contact {
  contact_id: number;
  user_id: string;
  name: string;
  role: string;
  last_message_time: string;
}

@Entry
@Component
struct ChatList {
  @State contacts: Contact[] = [];
  @State isLoading: boolean = false;
  private userManager: UserManager = UserManager.getInstance();
  
  aboutToAppear(): void {
    this.loadContacts();
  }
  
  async loadContacts(): Promise<void> {
    this.isLoading = true;
    try {
      const userId = this.userManager.getCurrentUser()?.id;
      const response = await HttpUtil.get(`/messages/contacts/${userId}`);
      
      if (response.success && response.data) {
        this.contacts = response.data as Contact[];
      }
    } catch (error) {
      console.error('加载联系人失败:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  openChat(contact: Contact) {
    router.pushUrl({
      url: 'pages/Chat',
      params: {
        contactId: contact.contact_id,
        contactName: contact.name,
        contactUserId: contact.user_id
      }
    });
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
        
        Text('聊天')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
        
        Blank()
        
        Image($r('sys.media.ohos_ic_public_add'))
          .width(24)
          .height(24)
          .onClick(() => {
            // TODO: 打开搜索用户页面
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#fff')
      
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.contacts.length === 0) {
        Column() {
          Text('暂无聊天记录')
            .fontSize(14)
            .fontColor('#999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.contacts, (contact: Contact) => {
            ListItem() {
              Row() {
                // 头像
                Text(contact.name.substring(0, 1))
                  .width(50)
                  .height(50)
                  .fontSize(20)
                  .fontColor('#fff')
                  .backgroundColor('#1890ff')
                  .borderRadius(25)
                  .textAlign(TextAlign.Center)
                  .padding({ top: 12 })
                
                Column({ space: 4 }) {
                  Row() {
                    Text(contact.name)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    
                    Text(contact.role === 'teacher' ? '教师' : '学生')
                      .fontSize(12)
                      .fontColor('#999')
                      .margin({ left: 8 })
                  }
                  
                  Text(contact.user_id)
                    .fontSize(12)
                    .fontColor('#999')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 12 })
                
                Image($r('sys.media.ohos_ic_public_arrow_right'))
                  .width(20)
                  .height(20)
                  .fillColor('#999')
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#fff')
            }
            .onClick(() => {
              this.openChat(contact);
            })
          })
        }
        .layoutWeight(1)
        .divider({
          strokeWidth: 1,
          color: '#f0f0f0'
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
