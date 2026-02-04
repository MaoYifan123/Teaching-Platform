// HTTP请求工具类
import http from '@ohos.net.http';

// 尝试使用局域网IP地址，请根据实际情况修改
// 可以在命令行运行 ipconfig 查看本机IP
const BASE_URL = 'http://192.168.182.1:3000/api';

export interface ApiResponse {
  success: boolean;
  message?: string;
  data?: Object;
}

export class HttpUtil {
  static async request(url: string, method: string = 'GET', data?: Object): Promise<ApiResponse> {
    const httpRequest = http.createHttp();
    
    const fullUrl = `${BASE_URL}${url}`;
    console.info(`HTTP ${method} ${fullUrl}`);
    
    let jsonData: string | undefined = undefined;
    if (data) {
      jsonData = JSON.stringify(data);
      console.info('请求数据:', jsonData);
    }
    
    try {
      const response = await httpRequest.request(
        `${BASE_URL}${url}`,
        {
          method: method === 'GET' ? http.RequestMethod.GET : 
                  method === 'POST' ? http.RequestMethod.POST : 
                  http.RequestMethod.PUT,
          header: {
            'Content-Type': 'application/json'
          },
          extraData: jsonData,
          expectDataType: http.HttpDataType.STRING,
          connectTimeout: 60000,
          readTimeout: 60000
        }
      );
      
      if (response.responseCode === 200) {
        return JSON.parse(response.result as string) as ApiResponse;
      } else {
        console.error(`HTTP错误: 状态码=${response.responseCode}, 响应=${response.result}`);
        const error: ApiResponse = { success: false, message: `HTTP Error: ${response.responseCode}` };
        return error;
      }
    } catch (err) {
      console.error('HTTP请求错误:', JSON.stringify(err));
      const error: ApiResponse = { success: false, message: `网络错误: ${err}` };
      return error;
    } finally {
      httpRequest.destroy();
    }
  }
  
  static get(url: string): Promise<ApiResponse> {
    return HttpUtil.request(url, 'GET');
  }
  
  static post(url: string, data: object): Promise<ApiResponse> {
    return HttpUtil.request(url, 'POST', data);
  }
  
  static postRaw(url: string, jsonString: string): Promise<ApiResponse> {
    return HttpUtil.requestRaw(url, 'POST', jsonString);
  }
  
  static put(url: string, data: object): Promise<ApiResponse> {
    return HttpUtil.request(url, 'PUT', data);
  }
  
  static async requestRaw(url: string, method: string, jsonData: string): Promise<ApiResponse> {
    const httpRequest = http.createHttp();
    
    const fullUrl = `${BASE_URL}${url}`;
    console.info(`HTTP ${method} ${fullUrl}`);
    console.info('请求数据(raw):', jsonData);
    
    try {
      const response = await httpRequest.request(
        fullUrl,
        {
          method: method === 'POST' ? http.RequestMethod.POST : http.RequestMethod.PUT,
          header: {
            'Content-Type': 'application/json'
          },
          extraData: jsonData,
          expectDataType: http.HttpDataType.STRING,
          connectTimeout: 60000,
          readTimeout: 60000
        }
      );
      
      if (response.responseCode === 200) {
        return JSON.parse(response.result as string) as ApiResponse;
      } else {
        console.error(`HTTP错误: 状态码=${response.responseCode}, 响应=${response.result}`);
        const error: ApiResponse = { success: false, message: `HTTP Error: ${response.responseCode}` };
        return error;
      }
    } catch (err) {
      console.error('HTTP请求错误:', JSON.stringify(err));
      const error: ApiResponse = { success: false, message: `网络错误: ${err}` };
      return error;
    } finally {
      httpRequest.destroy();
    }
  }
}
