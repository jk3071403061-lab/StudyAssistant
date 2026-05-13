/**
 * 图片管理器
 * 
 * 处理图片选择、验证和URI管理
 * 支持PNG和JPEG格式，最大文件大小5MB
 * 
 * 需求: 1.4, 15.1, 15.2, 15.3, 15.4, 15.5
 */
import { picker } from '@kit.CoreFileKit';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * ImageManager类
 * 
 * 提供图片选择和验证功能
 * 所有方法都是静态方法
 */
export class ImageManager {
  /**
   * 最大图片大小：5MB
   * 
   * 用于验证用户选择的图片文件大小
   */
  private static readonly MAX_IMAGE_SIZE: number = 5 * 1024 * 1024;
  
  /**
   * 支持的图片格式
   * 
   * 仅支持PNG和JPEG格式
   */
  private static readonly SUPPORTED_FORMATS: string[] = ['image/png', 'image/jpeg'];
  
  /**
   * 选择图片
   * 
   * 调用系统图片选择器，让用户从设备中选择图片
   * 
   * @returns Promise<string> 返回选中图片的URI，如果用户取消选择则返回空字符串
   * @throws BusinessError 如果图片选择器调用失败
   * 
   * @example
   * try {
   *   const imageUri = await ImageManager.selectImage();
   *   if (imageUri) {
   *     console.log('选中的图片URI:', imageUri);
   *   } else {
   *     console.log('用户取消了选择');
   *   }
   * } catch (error) {
   *   console.error('图片选择失败:', error);
   * }
   */
  static async selectImage(): Promise<string> {
    try {
      // 创建图片选择器配置
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1; // 只允许选择一张图片
      
      // 创建图片选择器
      const photoPicker = new picker.PhotoViewPicker();
      
      // 调用选择器
      const photoSelectResult = await photoPicker.select(photoSelectOptions);
      
      // 检查是否有选中的图片
      if (photoSelectResult && photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        return photoSelectResult.photoUris[0];
      }
      
      // 用户取消选择
      return '';
    } catch (error) {
      const err = error as BusinessError;
      console.error(`图片选择失败，错误码: ${err.code}, 错误信息: ${err.message}`);
      return '';
    }
  }
  
  /**
   * 验证图片格式
   * 
   * 检查图片的MIME类型是否为支持的格式（PNG或JPEG）
   * 
   * @param mimeType - 图片的MIME类型（例如：'image/png', 'image/jpeg'）
   * @returns 如果格式支持返回true，否则返回false
   * 
   * @example
   * const isValid = ImageManager.validateImageFormat('image/png');
   * console.log('PNG格式是否支持:', isValid); // true
   * 
   * const isValid2 = ImageManager.validateImageFormat('image/gif');
   * console.log('GIF格式是否支持:', isValid2); // false
   */
  static validateImageFormat(mimeType: string): boolean {
    return ImageManager.SUPPORTED_FORMATS.includes(mimeType);
  }
  
  /**
   * 验证图片大小
   * 
   * 检查图片文件大小是否在允许的范围内（不超过5MB）
   * 
   * @param fileSize - 图片文件大小（字节）
   * @returns 如果大小符合要求返回true，否则返回false
   * 
   * @example
   * const fileSize = 3 * 1024 * 1024; // 3MB
   * const isValid = ImageManager.validateImageSize(fileSize);
   * console.log('3MB图片是否有效:', isValid); // true
   * 
   * const largeFileSize = 6 * 1024 * 1024; // 6MB
   * const isValid2 = ImageManager.validateImageSize(largeFileSize);
   * console.log('6MB图片是否有效:', isValid2); // false
   */
  static validateImageSize(fileSize: number): boolean {
    return fileSize <= ImageManager.MAX_IMAGE_SIZE;
  }
  
  /**
   * 获取图片URI
   * 
   * 将文件路径转换为可用的图片URI
   * 在当前实现中，直接返回传入的文件路径
   * 
   * @param filePath - 图片文件路径
   * @returns 图片URI
   * 
   * @example
   * const uri = ImageManager.getImageUri('/data/storage/el2/base/haps/entry/files/photo.jpg');
   * console.log('图片URI:', uri);
   */
  static getImageUri(filePath: string): string {
    // 在HarmonyOS中，picker返回的URI可以直接使用
    // 如果需要转换或处理，可以在这里添加逻辑
    return filePath;
  }
}
