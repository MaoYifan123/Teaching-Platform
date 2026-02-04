import { router } from '@kit.ArkUI';
import { HttpUtil } from '../utils/HttpUtil';
import { UserManager } from '../utils/UserManager';
import { promptAction } from '@kit.ArkUI';

class SearchClassRequest {
  classCode: string = '';
  userId: string = '';
}

class CreateClassRequest {
  classCode: string = '';
  className: string = '';
  teacherId: string = '';
  description: string = '';
}

interface ClassInfo {
  id: number;
  class_code: string;
  class_name: string;
  teacher_name?: string;
  description: string;
}

@Entry
@Component
struct ClassList {
  @State classes: ClassInfo[] = [];
  @State isLoading: boolean = false;
  @State showSearchDialog: boolean = false;
  @State showCreateDialog: boolean = false;
  @State searchCode: string = '';
  @State searchResults: ClassInfo[] = [];
  @State newClassCode: string = '';
  @State newClassName: string = '';
  @State newClassDesc: string = '';
  private userManager: UserManager = UserManager.getInstance();
  
  aboutToAppear() {
    this.loadClasses();
  }
  
  async loadClasses(): Promise<void> {
    this.isLoading = true;
    try {
      const userId = this.userManager.getCurrentUser()?.user_id;
      const response = await HttpUtil.get(`/classes/my-classes/${userId}`);
      
      if (response.success && response.data) {
        this.classes = response.data as ClassInfo[];
      }
    } catch (error) {
      console.error('加载班级失败:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  async searchClass(): Promise<void> {
    if (!this.searchCode) {
      promptAction.showToast({ message: '请输入班级号' });
      return;
    }
    
    try {
      const response = await HttpUtil.get(`/classes/search?classCode=${this.searchCode}`);
      
      if (response.success && response.data) {
        this.searchResults = response.data as ClassInfo[];
        if (this.searchResults.length === 0) {
          promptAction.showToast({ message: '未找到相关班级' });
        }
      }
    } catch (error) {
      console.error('搜索班级失败:', error);
    }
  }
  
  async joinClass(classId: number): Promise<void> {
    const currentUser = UserManager.getInstance().getCurrentUser();
    if (!currentUser) return;
    
    try {
      const joinData: Record<string, Object> = {
        'classId': classId,
        'studentId': currentUser.id
      };
      const response = await HttpUtil.post('/classes/join', joinData);
      
      if (response.success) {
        promptAction.showToast({ message: '加入成功' });
        this.showSearchDialog = false;
        this.searchResults = [];
        this.searchCode = '';
        this.loadClasses();
      } else {
        promptAction.showToast({ message: response.message });
      }
    } catch (error) {
      console.error('加入班级失败:', error);
      promptAction.showToast({ message: '加入班级失败' });
    }
  }
  
  async createClass(): Promise<void> {
    if (!this.newClassCode) {
      promptAction.showToast({ message: '请填写班级号' });
      return;
    }
    
    if (!this.newClassName) {
      promptAction.showToast({ message: '请填写班级名称' });
      return;
    }
    
    const currentUser = UserManager.getInstance().getCurrentUser();
    if (!currentUser) return;
    
    try {
      let createData = new CreateClassRequest();
      createData.classCode = this.newClassCode;
      createData.className = this.newClassName;
      createData.teacherId = currentUser.user_id;
      createData.description = this.newClassDesc;
      const response = await HttpUtil.post('/classes/create', createData);
      
      if (response.success) {
        promptAction.showToast({ message: '创建成功' });
        this.showCreateDialog = false;
        this.newClassCode = '';
        this.newClassName = '';
        this.newClassDesc = '';
        this.loadClasses();
      } else {
        promptAction.showToast({ message: response.message });
      }
    } catch (error) {
      console.error('创建班级失败:', error);
    }
  }
  
  @Builder searchDialogContent() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showSearchDialog = false;
        })
      
      Column({ space: 16 }) {
        Text('搜索班级')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        
        TextInput({ placeholder: '请输入班级号' })
          .onChange((value) => {
            this.searchCode = value;
          })
        
        Button('搜索')
          .width('100%')
          .onClick(() => {
            this.searchClass();
          })
        
        if (this.searchResults.length > 0) {
          List() {
            ForEach(this.searchResults, (cls: ClassInfo) => {
              ListItem() {
                Row() {
                  Column({ space: 4 }) {
                    Text(cls.class_name)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    
                    Text(`班级号：${cls.class_code}`)
                      .fontSize(12)
                      .fontColor('#666')
                    
                    Text(`教师：${cls.teacher_name}`)
                      .fontSize(12)
                      .fontColor('#666')
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  
                  Button('加入')
                    .onClick(() => {
                      this.joinClass(cls.id);
                    })
                }
                .width('100%')
                .padding(12)
                .backgroundColor('#f5f5f5')
                .borderRadius(8)
                .margin({ top: 8 })
              }
            }, (cls: ClassInfo) => cls.id.toString())
          }
          .height(200)
        }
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
  
  @Builder createDialogContent() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showCreateDialog = false;
        })
      
      Column({ space: 16 }) {
        Text('创建班级')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
        
        TextInput({ placeholder: '班级号' })
          .onChange((value) => {
            this.newClassCode = value;
          })
        
        TextInput({ placeholder: '班级名称' })
          .onChange((value) => {
            this.newClassName = value;
          })
        
        TextInput({ placeholder: '班级描述（可选）' })
          .onChange((value) => {
            this.newClassDesc = value;
          })
        
        Button('创建')
          .width('100%')
          .onClick(() => {
            this.createClass();
          })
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
        
        Text('班级')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
        
        Blank()
        
        if (this.userManager.isTeacher()) {
          Button('创建班级')
            .fontSize(14)
            .onClick(() => {
              this.showCreateDialog = true;
            })
        } else {
          Button('加入班级')
            .fontSize(14)
            .onClick(() => {
              this.showSearchDialog = true;
            })
        }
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
      } else if (this.classes.length === 0) {
        Column() {
          Text(this.userManager.isTeacher() ? '还没有创建班级' : '还没有加入班级')
            .fontSize(14)
            .fontColor('#999')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.classes, (cls: ClassInfo) => {
            ListItem() {
              Column() {
                Row() {
                  Text(cls.class_name)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                  
                  Blank()
                  
                  Image($r('sys.media.ohos_ic_public_arrow_right'))
                    .width(20)
                    .height(20)
                    .fillColor('#999')
                }
                .width('100%')
                
                Text(`班级号：${cls.class_code}`)
                  .fontSize(14)
                  .fontColor('#666')
                  .margin({ top: 8 })
                
                if (cls.teacher_name) {
                  Text(`教师：${cls.teacher_name}`)
                    .fontSize(14)
                    .fontColor('#666')
                    .margin({ top: 4 })
                }
                
                if (cls.description) {
                  Text(cls.description)
                    .fontSize(12)
                    .fontColor('#999')
                    .margin({ top: 8 })
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#fff')
              .borderRadius(12)
            }
            .onClick(() => {
              router.pushUrl({
                url: 'pages/ClassDetail',
                params: { classInfo: cls }
              });
            })
          })
        }
        .layoutWeight(1)
        .padding(16)
      }
      
      // 搜索对话框
      if (this.showSearchDialog) {
        this.searchDialogContent()
      }
      
      // 创建对话框
      if (this.showCreateDialog) {
        this.createDialogContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
