import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';
import { promptAction } from '@kit.ArkUI';

class CreateAssignmentRequest {
  classId: number = 0;
  title: string = '';
  description: string = '';
  deadline: string = '';
  createdBy: number = 0;
}

interface ClassInfo {
  id: number;
  class_code: string;
  class_name: string;
}

interface Assignment {
  assignment_id: number;
  id?: number;
  title: string;
  description: string;
  deadline: string;
  created_at: string;
  submission_id?: number | null;
  submission_content?: string;
  submission_time?: string;
  score?: number;
  teacher_comment?: string;
}

@Entry
@Component
struct AssignmentList {
  @State classes: ClassInfo[] = [];
  @State selectedClassId: number = 0;
  @State assignments: Assignment[] = [];
  @State isLoading: boolean = false;
  @State showCreateDialog: boolean = false;
  @State newTitle: string = '';
  @State newDescription: string = '';
  @State newDeadline: string = '';
  private userManager: UserManager = UserManager.getInstance();
  
  aboutToAppear() {
    const currentUser = this.userManager.getCurrentUser();
    if (!currentUser) {
      router.replaceUrl({ url: 'pages/Login' });
      return;
    }
    
    const params = router.getParams() as Record<string, Object>;
    let classId: number | undefined = undefined;
    if (params && params['classId']) {
      classId = params['classId'] as number;
    }
    this.loadClasses(classId);
  }
  
  async loadClasses(preselectedClassId?: number): Promise<void> {
    try {
      const currentUser = this.userManager.getCurrentUser();
      if (!currentUser || !currentUser.user_id) {
        return;
      }
      
      const response = await HttpUtil.get(`/classes/my-classes/${currentUser.user_id}`);
      
      if (response.success && response.data) {
        this.classes = response.data as ClassInfo[];
        if (this.classes.length > 0) {
          if (preselectedClassId && this.classes.some(c => c.id === preselectedClassId)) {
            this.selectedClassId = preselectedClassId;
          } else {
            this.selectedClassId = this.classes[0].id;
          }
          this.loadAssignments();
        }
      }
    } catch (error) {
      console.error('加载班级失败:', error);
    }
  }
  
  async loadAssignments(): Promise<void> {
    if (!this.selectedClassId) return;
    
    this.isLoading = true;
    try {
      if (this.userManager.isStudent()) {
        const currentUser = this.userManager.getCurrentUser();
        if (!currentUser || !currentUser.user_id) {
          return;
        }
        const response = await HttpUtil.get(`/assignments/student/${currentUser.user_id}/status?classId=${this.selectedClassId}`);
        
        if (response.success && response.data) {
          this.assignments = response.data as Assignment[];
        }
      } else {
        const response = await HttpUtil.get(`/assignments/class/${this.selectedClassId}`);
        
        if (response.success && response.data) {
          this.assignments = response.data as Assignment[];
        }
      }
    } catch (error) {
      console.error('加载作业失败:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  async createAssignment(): Promise<void> {
    if (!this.newTitle) {
      promptAction.showToast({ message: '请填写作业标题' });
      return;
    }
    
    const currentUser = UserManager.getInstance().getCurrentUser();
    if (!currentUser || !currentUser.id) return;
    
    try {
      let assignmentData = new CreateAssignmentRequest();
      assignmentData.classId = this.selectedClassId;
      assignmentData.title = this.newTitle;
      assignmentData.description = this.newDescription;
      assignmentData.deadline = this.newDeadline;
      assignmentData.createdBy = currentUser.id;
      const response = await HttpUtil.post('/assignments/create', assignmentData);
      
      if (response.success) {
        promptAction.showToast({ message: '作业发布成功' });
        this.showCreateDialog = false;
        this.newTitle = '';
        this.newDescription = '';
        this.newDeadline = '';
        this.loadAssignments();
      }
    } catch (error) {
      console.error('发布作业失败:', error);
      promptAction.showToast({ message: '发布失败' });
    }
  }
  
  @Builder
  buildSubmissionStatus(assignment: Assignment) {
    if (assignment.submission_id !== null && assignment.submission_id !== undefined) {
      Text('已提交')
        .fontSize(12)
        .fontColor('#52c41a')
        .padding({ left: 8, right: 8, top: 2, bottom: 2 })
        .backgroundColor('#f6ffed')
        .borderRadius(4)
    } else {
      Text('未提交')
        .fontSize(12)
        .fontColor('#ff4d4f')
        .padding({ left: 8, right: 8, top: 2, bottom: 2 })
        .backgroundColor('#fff2f0')
        .borderRadius(4)
    }
  }
  
  @Builder
  createDialogContent() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showCreateDialog = false;
        })
      
      Column({ space: 16 }) {
        Text('发布作业')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        
        TextInput({ placeholder: '作业标题' })
          .onChange((value) => {
            this.newTitle = value;
          })
        
        TextArea({ placeholder: '作业描述' })
          .height(100)
          .onChange((value) => {
            this.newDescription = value;
          })
        
        TextInput({ placeholder: '截止时间（可选）' })
          .onChange((value) => {
            this.newDeadline = value;
          })
        
        Row() {
          Button('取消')
            .layoutWeight(1)
            .backgroundColor('#f5f5f5')
            .fontColor('#333')
            .onClick(() => {
              this.showCreateDialog = false;
            })
          
          Button('发布')
            .layoutWeight(1)
            .margin({ left: 12 })
            .onClick(() => {
              this.createAssignment();
            })
        }
        .width('100%')
      }
      .width('80%')
      .padding(20)
      .backgroundColor('#fff')
      .borderRadius(12)
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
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
        
        Text('作业')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
        
        Blank()
        
        if (this.userManager.isTeacher()) {
          Button('发布作业')
            .fontSize(14)
            .onClick(() => {
              this.showCreateDialog = true;
            })
        }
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
                  this.loadAssignments();
                })
            }, (cls: ClassInfo) => cls.id.toString())
          }
          .padding(12)
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .backgroundColor('#fff')
      }
      
      // 作业列表
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.assignments.length === 0) {
        Column() {
          Text('暂无作业')
            .fontSize(14)
            .fontColor('#999')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.assignments, (assignment: Assignment) => {
            ListItem() {
              Column({ space: 8 }) {
                Text(assignment.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                
                if (assignment.description) {
                  Text(assignment.description)
                    .fontSize(14)
                    .fontColor('#666')
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                
                Row() {
                  if (assignment.deadline) {
                    Text(`截止：${assignment.deadline}`)
                      .fontSize(12)
                      .fontColor('#ff4d4f')
                  }
                  
                  Blank()
                  
                  if (this.userManager.isStudent()) {
                    this.buildSubmissionStatus(assignment)
                  }
                  
                  Image($r('sys.media.ohos_ic_public_arrow_right'))
                    .width(16)
                    .height(16)
                    .fillColor('#999')
                    .margin({ left: 8 })
                }
                .width('100%')
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#fff')
              .borderRadius(12)
            }
            .onClick(() => {
              router.pushUrl({
                url: 'pages/AssignmentDetail',
                params: {
                  assignmentId: assignment.assignment_id,
                  assignment: assignment
                }
              });
            })
          }, (assignment: Assignment) => (assignment.assignment_id || assignment.id || 0).toString())
        }
        .layoutWeight(1)
        .padding(16)
      }
      
      // 创建作业对话框
      if (this.showCreateDialog) {
        this.createDialogContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
