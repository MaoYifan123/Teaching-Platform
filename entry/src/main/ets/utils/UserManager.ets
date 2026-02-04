// 用户状态管理
import { preferences } from '@kit.ArkData';

export interface UserInfo {
  id: number;
  user_id: string;
  name: string;
  role: 'teacher' | 'student';
}

export class UserManager {
  private static instance: UserManager;
  private currentUser: UserInfo | null = null;
  private dataPreferences: preferences.Preferences | null = null;
  
  private constructor() {}
  
  static getInstance(): UserManager {
    if (!UserManager.instance) {
      UserManager.instance = new UserManager();
    }
    return UserManager.instance;
  }
  
  async init(context: Context) {
    try {
      this.dataPreferences = await preferences.getPreferences(context, 'user_data');
      const userStr = await this.dataPreferences.get('currentUser', '') as string;
      if (userStr) {
        this.currentUser = JSON.parse(userStr);
      }
    } catch (error) {
      console.error('初始化用户管理器失败:', error);
    }
  }
  
  async setCurrentUser(user: UserInfo) {
    this.currentUser = user;
    if (this.dataPreferences) {
      await this.dataPreferences.put('currentUser', JSON.stringify(user));
      await this.dataPreferences.flush();
    }
  }
  
  getCurrentUser(): UserInfo | null {
    return this.currentUser;
  }
  
  async logout() {
    this.currentUser = null;
    if (this.dataPreferences) {
      await this.dataPreferences.delete('currentUser');
      await this.dataPreferences.flush();
    }
  }
  
  isLoggedIn(): boolean {
    return this.currentUser !== null;
  }
  
  isTeacher(): boolean {
    return this.currentUser?.role === 'teacher';
  }
  
  isStudent(): boolean {
    return this.currentUser?.role === 'student';
  }
}
