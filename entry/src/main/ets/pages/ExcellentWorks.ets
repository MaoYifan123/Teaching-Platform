import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';

interface ClassInfo {
  id: number;
  class_name: string;
}

interface ExcellentWork {
  id: number;
  assignment_title: string;
  student_name: string;
  student_user_id: string;
  content: string;
  score: number;
  comment: string;
  graded_at: string;
}

@Entry
@Component
struct ExcellentWorks {
  @State classes: ClassInfo[] = [];
  @State selectedClassId: number = 0;
  @State works: ExcellentWork[] = [];
  @State isLoading: boolean = false;
  private userManager: UserManager = UserManager.getInstance();
  
  aboutToAppear() {
    this.loadClasses();
  }
  
  async loadClasses(): Promise<void> {
    try {
      const userId = this.userManager.getCurrentUser()?.user_id;
      const response = await HttpUtil.get(`/classes/my-classes/${userId}`);
      
      if (response.success && response.data) {
        this.classes = response.data as ClassInfo[];
        if (this.classes.length > 0) {
          this.selectedClassId = this.classes[0].id;
          this.loadExcellentWorks();
        }
      }
    } catch (error) {
      console.error('加载班级失败:', error);
    }
  }
  
  async loadExcellentWorks(): Promise<void> {
    if (!this.selectedClassId) return;
    
    this.isLoading = true;
    try {
      const response = await HttpUtil.get(`/assignments/class/${this.selectedClassId}/excellent`);
      
      if (response.success && response.data) {
        this.works = response.data as ExcellentWork[];
      }
    } catch (error) {
      console.error('加载优秀作业失败:', error);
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
        
        Text('优秀作业')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#fff')
      .shadow({ radius: 2, color: '#0000001a', offsetY: 2 })
      
      // 班级选择
      if (this.classes.length > 0) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.classes, (cls: ClassInfo) => {
              Text(cls.class_name)
                .fontSize(14)
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .backgroundColor(this.selectedClassId === cls.id ? '#1890ff' : '#f0f0f0')
                .fontColor(this.selectedClassId === cls.id ? '#fff' : '#333')
                .borderRadius(16)
                .onClick(() => {
                  this.selectedClassId = cls.id;
                  this.loadExcellentWorks();
                })
            })
          }
          .padding(12)
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .backgroundColor('#fff')
      }
      
      // 优秀作业列表
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.works.length === 0) {
        Column() {
          Text('⭐')
            .fontSize(60)
          
          Text('暂无优秀作业')
            .fontSize(14)
            .fontColor('#999')
            .margin({ top: 12 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.works, (work: ExcellentWork) => {
            ListItem() {
              Column({ space: 12 }) {
                Row() {
                  Text('⭐')
                    .fontSize(20)
                  
                  Text(work.assignment_title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .margin({ left: 8 })
                }
                
                Row() {
                  Text('作者：')
                    .fontSize(14)
                    .fontColor('#666')
                  
                  Text(work.student_name)
                    .fontSize(14)
                  
                  Text(`(${work.student_user_id})`)
                    .fontSize(12)
                    .fontColor('#999')
                    .margin({ left: 4 })
                  
                  Blank()
                  
                  if (work.score !== null) {
                    Text(`分数：${work.score}`)
                      .fontSize(14)
                      .fontColor('#52c41a')
                      .fontWeight(FontWeight.Medium)
                  }
                }
                .width('100%')
                
                Column({ space: 8 }) {
                  Text('作业内容：')
                    .fontSize(13)
                    .fontColor('#666')
                    .alignSelf(ItemAlign.Start)
                  
                  Text(work.content)
                    .fontSize(14)
                    .padding(12)
                    .backgroundColor('#f5f5f5')
                    .borderRadius(8)
                    .width('100%')
                }
                
                if (work.comment) {
                  Column({ space: 8 }) {
                    Text('教师评语：')
                      .fontSize(13)
                      .fontColor('#666')
                      .alignSelf(ItemAlign.Start)
                    
                    Text(work.comment)
                      .fontSize(14)
                      .fontColor('#52c41a')
                      .padding(12)
                      .backgroundColor('#f6ffed')
                      .borderRadius(8)
                      .width('100%')
                  }
                }
                
                if (work.graded_at) {
                  Text(`批改时间：${work.graded_at}`)
                    .fontSize(12)
                    .fontColor('#999')
                    .alignSelf(ItemAlign.End)
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#fff')
              .borderRadius(12)
              .alignItems(HorizontalAlign.Start)
            }
          })
        }
        .layoutWeight(1)
        .padding(16)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
