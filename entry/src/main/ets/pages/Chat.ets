import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';
import { promptAction } from '@kit.ArkUI';

class SendMessageRequest {
  fromUserId: string = '';
  toUserId: string = '';
  content: string = '';
}

interface Message {
  id: number;
  from_user_id: number;
  to_user_id: number;
  content: string;
  created_at: string;
  from_name: string;
}

@Entry
@Component
struct Chat {
  @State messages: Message[] = [];
  @State inputText: string = '';
  @State contactId: number = 0;
  @State contactName: string = '';
  @State contactUserId: string = '';
  private userManager: UserManager = UserManager.getInstance();
  private scroller: Scroller = new Scroller();
  private refreshTimer: number = -1;
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.contactId = params['contactId'] as number;
    this.contactName = params['contactName'] as string;
    this.contactUserId = params['contactUserId'] as string;
  }

  onPageShow(): void {
    if (this.refreshTimer !== -1) return;
    this.loadMessages();
    this.refreshTimer = setInterval((): void => {
      this.loadMessages();
    }, 3000);
  }

  onPageHide(): void {
    this.stopPolling();
  }

  aboutToDisappear(): void {
    this.stopPolling();
  }

  private stopPolling(): void {
    if (this.refreshTimer === -1) return;
    clearInterval(this.refreshTimer);
    this.refreshTimer = -1;
  }
  
  async loadMessages(): Promise<void> {
    const currentUser = UserManager.getInstance().getCurrentUser();
    if (!currentUser) return;
    
    try {
      const response = await HttpUtil.get(`/messages/history?user1=${currentUser.id}&user2=${this.contactId}`);
      
      if (response.success && response.data) {
        this.messages = response.data as Message[];
      } else {
        this.messages = [];
      }
      // 滚动到底部
      setTimeout(() => {
        this.scroller.scrollEdge(Edge.Bottom);
      }, 100);
    } catch (error) {
      console.error('加载消息失败:', error);
    }
  }
  
  async sendMessage() {
    if (!this.inputText.trim()) {
      return;
    }
    
    const currentUser = UserManager.getInstance().getCurrentUser();
    if (!currentUser) {
      console.error('当前用户为空');
      return;
    }
    
    console.info('当前用户user_id:', currentUser.user_id);
    console.info('联系人userId:', this.contactUserId);
    
    try {
      // 完全按照Login的方式使用类实例
      let messageData = new SendMessageRequest();
      messageData.fromUserId = currentUser.user_id;
      messageData.toUserId = this.contactUserId;
      messageData.content = this.inputText;
      console.info('发送消息数据:', JSON.stringify(messageData));
      
      const response = await HttpUtil.post('/messages/send', messageData);
      console.info('发送消息响应:', JSON.stringify(response));
      
      if (response.success) {
        this.inputText = '';
        await this.loadMessages();
      } else {
        promptAction.showToast({ message: '发送失败' });
      }
    } catch (error) {
      console.error('发送消息失败:', error);
      promptAction.showToast({ message: '发送失败' });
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
        
        Column() {
          Text(this.contactName)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
          
          Text(this.contactUserId)
            .fontSize(12)
            .fontColor('#666')
        }
        .margin({ left: 12 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#fff')
      .shadow({ radius: 2, color: '#0000001a', offsetY: 2 })
      
      // 消息列表
      Scroll(this.scroller) {
        Column({ space: 12 }) {
          ForEach(this.messages, (msg: Message) => {
            Row() {
              if (msg.from_user_id === this.userManager.getCurrentUser()?.id) {
                // 自己发送的消息（右侧）
                Blank()
                
                Column() {
                  Text(msg.content)
                    .fontSize(15)
                    .fontColor('#fff')
                    .padding(12)
                    .backgroundColor('#1890ff')
                    .borderRadius(8)
                    .maxLines(100)
                    .wordBreak(WordBreak.BREAK_ALL)
                }
                .alignItems(HorizontalAlign.End)
              } else {
                // 对方发送的消息（左侧）
                Column() {
                  Text(msg.from_name)
                    .fontSize(12)
                    .fontColor('#999')
                    .margin({ bottom: 4 })
                  
                  Text(msg.content)
                    .fontSize(15)
                    .fontColor('#333')
                    .padding(12)
                    .backgroundColor('#f0f0f0')
                    .borderRadius(8)
                    .maxLines(100)
                    .wordBreak(WordBreak.BREAK_ALL)
                }
                .alignItems(HorizontalAlign.Start)
                
                Blank()
              }
            }
            .width('100%')
          })
        }
        .width('100%')
        .padding(12)
      }
      .layoutWeight(1)
      .backgroundColor('#f5f5f5')
      .scrollBar(BarState.Off)
      
      // 输入框
      Row() {
        TextInput({ placeholder: '请输入消息', text: this.inputText })
          .layoutWeight(1)
          .backgroundColor('#f0f0f0')
          .borderRadius(20)
          .onChange((value) => {
            this.inputText = value;
          })
        
        Button('发送')
          .margin({ left: 8 })
          .backgroundColor('#1890ff')
          .borderRadius(20)
          .onClick(() => {
            this.sendMessage();
          })
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#fff')
      .shadow({ radius: 2, color: '#0000001a', offsetY: -2 })
    }
    .width('100%')
    .height('100%')
  }
}
