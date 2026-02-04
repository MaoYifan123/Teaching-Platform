import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';

interface ClassInfo {
  id: number;
  class_code: string;
  class_name: string;
  teacher_name?: string;
  description: string;
}

interface Member {
  id: number;
  user_id: string;
  name: string;
}

@Entry
@Component
struct ClassDetail {
  @State classInfo: ClassInfo | null = null;
  @State members: Member[] = [];
  @State currentTab: number = 0;
  private userManager: UserManager = UserManager.getInstance();
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.classInfo = params['classInfo'] as ClassInfo;
    this.loadMembers();
  }
  
  async loadMembers(): Promise<void> {
    if (!this.classInfo) return;
    
    try {
      const response = await HttpUtil.get(`/classes/${this.classInfo.id}/members`);
      
      if (response.success && response.data) {
        this.members = response.data as Member[];
      }
    } catch (error) {
      console.error('加载成员失败:', error);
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
        
        Text(this.classInfo?.class_name || '')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#fff')
      .shadow({ radius: 2, color: '#0000001a', offsetY: 2 })
      
      // Tab切换
      Tabs({ index: this.currentTab }) {
        TabContent() {
          // 作业列表
          Column() {
            Button('查看作业')
              .width('90%')
              .margin({ top: 20 })
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/AssignmentList',
                  params: { classId: this.classInfo?.id }
                });
              })
          }
          .width('100%')
          .height('100%')
        }
        .tabBar('作业')
        
        TabContent() {
          // 成员列表
          if (this.members.length === 0) {
            Column() {
              Text('暂无成员')
                .fontSize(14)
                .fontColor('#999')
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          } else {
            List({ space: 1 }) {
              ForEach(this.members, (member: Member) => {
                ListItem() {
                  Row() {
                    Text(member.name.substring(0, 1))
                      .width(40)
                      .height(40)
                      .fontSize(18)
                      .fontColor('#fff')
                      .backgroundColor('#52c41a')
                      .borderRadius(20)
                      .textAlign(TextAlign.Center)
                      .padding({ top: 8 })
                    
                    Column({ space: 4 }) {
                      Text(member.name)
                        .fontSize(15)
                        .fontWeight(FontWeight.Medium)
                      
                      Text(member.user_id)
                        .fontSize(12)
                        .fontColor('#666')
                    }
                    .alignItems(HorizontalAlign.Start)
                    .margin({ left: 12 })
                    
                    Blank()
                    
                    Button('聊天')
                      .fontSize(12)
                      .onClick(() => {
                        router.pushUrl({
                          url: 'pages/Chat',
                          params: {
                            contactId: member.id,
                            contactName: member.name,
                            contactUserId: member.user_id
                          }
                        });
                      })
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor('#fff')
                }
              })
            }
            .width('100%')
            .height('100%')
            .divider({
              strokeWidth: 1,
              color: '#f0f0f0'
            })
          }
        }
        .tabBar('成员')
        
        TabContent() {
          // 班级信息
          Column({ space: 16 }) {
            Row() {
              Text('班级号：')
                .fontSize(14)
                .fontColor('#666')
              
              Text(this.classInfo?.class_code || '')
                .fontSize(14)
            }
            .width('90%')
            
            Row() {
              Text('班级名称：')
                .fontSize(14)
                .fontColor('#666')
              
              Text(this.classInfo?.class_name || '')
                .fontSize(14)
            }
            .width('90%')
            
            if (this.classInfo?.teacher_name) {
              Row() {
                Text('教师：')
                  .fontSize(14)
                  .fontColor('#666')
                
                Text(this.classInfo.teacher_name)
                  .fontSize(14)
              }
              .width('90%')
            }
            
            if (this.classInfo?.description) {
              Column({ space: 8 }) {
                Text('班级描述：')
                  .fontSize(14)
                  .fontColor('#666')
                  .alignSelf(ItemAlign.Start)
                
                Text(this.classInfo.description)
                  .fontSize(14)
              }
              .width('90%')
              .alignItems(HorizontalAlign.Start)
            }
          }
          .width('100%')
          .padding(20)
        }
        .tabBar('信息')
      }
      .layoutWeight(1)
      .onChange((index) => {
        this.currentTab = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
