import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';
import { promptAction } from '@kit.ArkUI';

class GradeRequest {
  submissionId: number = 0;
  score: number = 0;
  comment: string = '';
}

class ExcellentRequest {
  submissionId: number = 0;
  isExcellent: number = 0;
}

interface Assignment {
  id?: number;
  assignment_id?: number;
  title: string;
  description: string;
  deadline: string;
  submission_id?: number | null;
  content?: string;
  score?: number;
  comment?: string;
  submitted_at?: string;
}

interface Submission {
  id: number;
  student_id: number;
  student_name: string;
  user_id: string;
  content: string;
  score: number;
  comment: string;
  is_excellent: boolean;
  submitted_at: string;
}

@Entry
@Component
struct AssignmentDetail {
  @State assignment: Assignment | null = null;
  @State assignmentId: number = 0;
  @State submissions: Submission[] = [];
  @State isLoading: boolean = false;
  @State selectedSubmission: Submission | null = null;
  @State showGradeDialog: boolean = false;
  @State gradeScore: string = '';
  @State gradeComment: string = '';
  private userManager: UserManager = UserManager.getInstance();
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.assignment = params['assignment'] as Assignment;
    this.assignmentId = params['assignmentId'] as number;
    
    // 如果assignmentId未传递，从assignment对象获取
    if (!this.assignmentId && this.assignment) {
      this.assignmentId = this.assignment.assignment_id || this.assignment.id || 0;
    }
    
    // 调试：打印assignment对象
    console.log('AssignmentDetail assignment:', JSON.stringify(this.assignment));
    console.log('AssignmentDetail submission_id:', this.assignment?.submission_id);
    console.log('AssignmentDetail score:', this.assignment?.score);
    console.log('AssignmentDetail comment:', this.assignment?.comment);
    
    if (this.userManager.isTeacher()) {
      this.loadSubmissions();
    }
  }
  
  async loadSubmissions(): Promise<void> {
    this.isLoading = true;
    try {
      const response = await HttpUtil.get(`/assignments/${this.assignmentId}/submissions`);
      
      if (response.success && response.data) {
        this.submissions = response.data as Submission[];
      }
    } catch (error) {
      console.error('加载提交列表失败:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  openGradeDialog(submission: Submission) {
    this.selectedSubmission = submission;
    this.gradeScore = submission.score ? submission.score.toString() : '';
    this.gradeComment = submission.comment || '';
    this.showGradeDialog = true;
  }
  
  async gradeSubmission(): Promise<void> {
    if (!this.selectedSubmission) return;
    
    try {
      let gradeData = new GradeRequest();
      gradeData.submissionId = this.selectedSubmission.id;
      gradeData.score = this.gradeScore ? parseInt(this.gradeScore) : 0;
      gradeData.comment = this.gradeComment;
      const response = await HttpUtil.put('/assignments/grade', gradeData);
      
      if (response.success) {
        promptAction.showToast({ message: '批改成功' });
        this.showGradeDialog = false;
        this.loadSubmissions();
      }
    } catch (error) {
      console.error('批改失败:', error);
      promptAction.showToast({ message: '批改失败' });
    }
  }
  
  async toggleExcellent(submission: Submission): Promise<void> {
    try {
      let excellentData = new ExcellentRequest();
      excellentData.submissionId = submission.id;
      excellentData.isExcellent = submission.is_excellent ? 0 : 1;
      const response = await HttpUtil.put('/assignments/excellent', excellentData);
      
      if (response.success) {
        promptAction.showToast({ message: submission.is_excellent ? '已取消优秀作业' : '已设为优秀作业' });
        this.loadSubmissions();
      }
    } catch (error) {
      console.error('设置优秀作业失败:', error);
    }
  }
  
  @Builder gradeDialogContent() {
    Column({ space: 16 }) {
      Text('批改作业')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
      
      Text(`学生：${this.selectedSubmission?.student_name}`)
        .fontSize(14)
      
      Text('作业内容：')
        .fontSize(14)
        .fontColor('#666')
        .alignSelf(ItemAlign.Start)
      
      Text(this.selectedSubmission?.content || '')
        .fontSize(14)
        .padding(12)
        .backgroundColor('#f5f5f5')
        .borderRadius(8)
        .width('100%')
      
      TextInput({ placeholder: '分数', text: this.gradeScore })
        .type(InputType.Number)
        .onChange((value) => {
          this.gradeScore = value;
        })
      
      TextArea({ placeholder: '评语', text: this.gradeComment })
        .height(100)
        .onChange((value) => {
          this.gradeComment = value;
        })
      
      Row() {
        Button('取消')
          .layoutWeight(1)
          .backgroundColor('#f5f5f5')
          .fontColor('#333')
          .onClick(() => {
            this.showGradeDialog = false;
          })
        
        Button('提交')
          .layoutWeight(1)
          .margin({ left: 12 })
          .onClick(() => {
            this.gradeSubmission();
          })
      }
      .width('100%')
    }
    .padding(20)
    .backgroundColor('#fff')
    .borderRadius(12)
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
        
        Text('作业详情')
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
          Column({ space: 12 }) {
            Text(this.assignment?.title || '')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
            
            if (this.assignment?.description) {
              Text(this.assignment.description)
                .fontSize(14)
                .fontColor('#666')
            }
            
            if (this.assignment?.deadline) {
              Row() {
                Image($r('sys.media.ohos_ic_public_clock'))
                  .width(16)
                  .height(16)
                  .fillColor('#ff4d4f')
                
                Text(`截止时间：${this.assignment.deadline}`)
                  .fontSize(12)
                  .fontColor('#ff4d4f')
                  .margin({ left: 4 })
              }
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#fff')
          .borderRadius(12)
          .alignItems(HorizontalAlign.Start)
          
          // 教师视图：提交列表
          if (this.userManager.isTeacher()) {
            Column({ space: 8 }) {
              Text(`提交情况（${this.submissions.length}人）`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .margin({ bottom: 8 })
              
              if (this.isLoading) {
                LoadingProgress()
                  .width(40)
                  .height(40)
              } else if (this.submissions.length === 0) {
                Text('暂无提交')
                  .fontSize(14)
                  .fontColor('#999')
                  .padding(20)
              } else {
                ForEach(this.submissions, (submission: Submission) => {
                  Column({ space: 8 }) {
                    Row() {
                      Text(submission.student_name)
                        .fontSize(15)
                        .fontWeight(FontWeight.Medium)
                      
                      Text(`(${submission.user_id})`)
                        .fontSize(12)
                        .fontColor('#666')
                        .margin({ left: 4 })
                      
                      Blank()
                      
                      if (submission.is_excellent) {
                        Text('⭐ 优秀')
                          .fontSize(12)
                          .fontColor('#f5222d')
                      }
                    }
                    .width('100%')
                    
                    Text(submission.content)
                      .fontSize(14)
                      .fontColor('#666')
                      .maxLines(3)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    
                    Row() {
                      Text(`提交时间：${submission.submitted_at}`)
                        .fontSize(12)
                        .fontColor('#999')
                    }
                    
                    if (submission.score !== null) {
                      Row() {
                        Text(`分数：${submission.score}`)
                          .fontSize(12)
                          .fontColor('#52c41a')
                        
                        if (submission.comment) {
                          Text(`评语：${submission.comment}`)
                            .fontSize(12)
                            .fontColor('#666')
                            .margin({ left: 12 })
                            .maxLines(1)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                        }
                      }
                    }
                    
                    Row({ space: 8 }) {
                      Button('批改')
                        .fontSize(12)
                        .height(32)
                        .onClick(() => {
                          this.openGradeDialog(submission);
                        })
                      
                      Button(submission.is_excellent ? '取消优秀' : '设为优秀')
                        .fontSize(12)
                        .height(32)
                        .backgroundColor(submission.is_excellent ? '#f5f5f5' : '#faad14')
                        .fontColor(submission.is_excellent ? '#333' : '#fff')
                        .onClick(() => {
                          this.toggleExcellent(submission);
                        })
                    }
                    .margin({ top: 8 })
                  }
                  .width('100%')
                  .padding(12)
                  .backgroundColor('#fafafa')
                  .borderRadius(8)
                })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#fff')
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)
          } else {
            // 学生视图：显示提交状态和评语
            Column({ space: 16 }) {
              if (this.assignment && this.assignment.submission_id) {
                // 已提交，显示提交信息
                Column({ space: 12 }) {
                  Row() {
                    Text('提交状态')
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                    
                    Blank()
                    
                    Text('已提交')
                      .fontSize(14)
                      .fontColor('#52c41a')
                      .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                      .backgroundColor('#f6ffed')
                      .borderRadius(4)
                  }
                  .width('100%')
                  
                  if (this.assignment.submitted_at) {
                    Text(`提交时间：${this.assignment.submitted_at}`)
                      .fontSize(12)
                      .fontColor('#999')
                  }
                  
                  Text('作业内容：')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .alignSelf(ItemAlign.Start)
                  
                  Text(this.assignment.content || '')
                    .fontSize(14)
                    .padding(12)
                    .backgroundColor('#f5f5f5')
                    .borderRadius(8)
                    .width('100%')
                  
                  if (this.assignment.score !== null && this.assignment.score !== undefined) {
                    Column({ space: 8 }) {
                      Divider()
                        .margin({ top: 8, bottom: 8 })
                      
                      Row() {
                        Text('成绩：')
                          .fontSize(14)
                          .fontWeight(FontWeight.Medium)
                        
                        Text(`${this.assignment.score}分`)
                          .fontSize(18)
                          .fontColor('#1890ff')
                          .fontWeight(FontWeight.Bold)
                      }
                      
                      if (this.assignment.comment) {
                        Column({ space: 4 }) {
                          Text('教师评语：')
                            .fontSize(14)
                            .fontWeight(FontWeight.Medium)
                            .alignSelf(ItemAlign.Start)
                          
                          Text(this.assignment.comment)
                            .fontSize(14)
                            .fontColor('#666')
                            .padding(12)
                            .backgroundColor('#fff7e6')
                            .borderRadius(8)
                            .width('100%')
                        }
                        .width('100%')
                        .alignItems(HorizontalAlign.Start)
                      }
                    }
                    .width('100%')
                  } else {
                    Text('教师暂未批改')
                      .fontSize(14)
                      .fontColor('#999')
                      .margin({ top: 8 })
                  }
                  
                  Button('重新提交')
                    .width('100%')
                    .height(45)
                    .fontSize(16)
                    .backgroundColor('#faad14')
                    .borderRadius(8)
                    .margin({ top: 12 })
                    .onClick(() => {
                      router.pushUrl({
                        url: 'pages/SubmitAssignment',
                        params: {
                          assignmentId: this.assignmentId,
                          assignment: this.assignment
                        }
                      });
                    })
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#fff')
                .borderRadius(12)
                .alignItems(HorizontalAlign.Start)
              } else {
                // 未提交，显示提交按钮
                Button('提交作业')
                  .width('90%')
                  .height(45)
                  .fontSize(16)
                  .backgroundColor('#1890ff')
                  .borderRadius(8)
                  .onClick(() => {
                    router.pushUrl({
                      url: 'pages/SubmitAssignment',
                      params: {
                        assignmentId: this.assignmentId,
                        assignment: this.assignment
                      }
                    });
                  })
              }
            }
            .width('100%')
          }
        }
        .padding(16)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
    .bindContentCover(this.showGradeDialog, this.gradeDialogContent(), {
      modalTransition: ModalTransition.DEFAULT,
      onDisappear: () => {
        this.showGradeDialog = false;
      }
    })
  }
}
