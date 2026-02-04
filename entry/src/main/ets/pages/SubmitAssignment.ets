import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';
import { promptAction } from '@kit.ArkUI';

class SubmitRequest {
  assignmentId: number = 0;
  studentId: string = '';
  content: string = '';
}

interface Assignment {
  assignment_id: number;
  id?: number;
  title: string;
  description: string;
}

@Entry
@Component
struct SubmitAssignment {
  @State assignment: Assignment | null = null;
  @State assignmentId: number = 0;
  @State content: string = '';
  @State isLoading: boolean = false;
  private userManager: UserManager = UserManager.getInstance();
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.assignment = params['assignment'] as Assignment;
    this.assignmentId = params['assignmentId'] as number;
    
    // 如果assignmentId未传递，从assignment对象获取
    if (!this.assignmentId && this.assignment) {
      this.assignmentId = this.assignment.assignment_id || this.assignment.id || 0;
    }
  }
  
  async submit(): Promise<void> {
    if (!this.content.trim()) {
      promptAction.showToast({ message: '请填写作业内容' });
      return;
    }
    
    if (!this.assignmentId) {
      promptAction.showToast({ message: '作业ID不存在' });
      console.error('assignmentId为空:', this.assignmentId);
      return;
    }
    
    this.isLoading = true;
    
    const currentUser = UserManager.getInstance().getCurrentUser();
    if (!currentUser) return;
    
    try {
      let submitData = new SubmitRequest();
      submitData.assignmentId = this.assignmentId;
      submitData.studentId = currentUser.user_id;
      submitData.content = this.content;
      const response = await HttpUtil.post('/assignments/submit', submitData);
      
      if (response.success) {
        promptAction.showToast({ message: '提交成功' });
        router.back();
      } else {
        promptAction.showToast({ message: response.message || '提交失败' });
      }
    } catch (error) {
      console.error('提交作业失败:', error);
      promptAction.showToast({ message: '提交失败' });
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
        
        Text('提交作业')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#fff')
      .shadow({ radius: 2, color: '#0000001a', offsetY: 2 })
      
      Scroll() {
        Column({ space: 16 }) {
          // 作业信息
          Column({ space: 8 }) {
            Text(this.assignment?.title || '')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
            
            if (this.assignment?.description) {
              Text(this.assignment.description)
                .fontSize(14)
                .fontColor('#666')
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#fff')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Start)
          
          // 作业内容输入
          Column({ space: 8 }) {
            Text('作业内容')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .alignSelf(ItemAlign.Start)
            
            TextArea({ placeholder: '请输入作业内容...' })
              .height(200)
              .backgroundColor('#f5f5f5')
              .borderRadius(8)
              .onChange((value) => {
                this.content = value;
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#fff')
          .borderRadius(12)
          
          Button(this.isLoading ? '提交中...' : '提交作业')
            .width('90%')
            .height(45)
            .fontSize(16)
            .backgroundColor('#1890ff')
            .borderRadius(8)
            .enabled(!this.isLoading)
            .onClick(() => {
              this.submit();
            })
        }
        .padding(16)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
