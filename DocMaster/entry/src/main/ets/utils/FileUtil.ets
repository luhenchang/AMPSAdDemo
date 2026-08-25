import { picker } from '@kit.CoreFileKit';
import { fileIo } from '@kit.CoreFileKit';
import { DocFileInfo } from '../model/DocModel';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 文件工具类
 * 负责文件选择、保存、读取、信息获取等
 */
export class FileUtil {

  /**
   * 通过系统文件选择器选择单个文件
   */
  static async pickSingleFile(context: common.UIAbilityContext, types?: string[]): Promise<DocFileInfo | null> {
    const results = await FileUtil.pickFiles(context, types, 1);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * 通过系统文件选择器选择多个文件
   */
  static async pickFiles(context: common.UIAbilityContext, types?: string[], maxCount: number = 100): Promise<DocFileInfo[]> {
    return new Promise((resolve) => {
      const docPicker = new picker.DocumentViewPicker(context);
      const selectOptions = new picker.DocumentSelectOptions();
      selectOptions.maxSelectNumber = maxCount;
      if (types && types.length > 0) {
        selectOptions.fileSuffixFilters = types;
      }

      docPicker.select(selectOptions).then((uris: string[]) => {
        const fileInfoList: DocFileInfo[] = [];
        for (const uri of uris) {
          const info = FileUtil.getFileInfoFromUri(uri);
          if (info) {
            fileInfoList.push(info);
          }
        }
        resolve(fileInfoList);
      }).catch((err: BusinessError) => {
        console.error('DocMaster', 'pickFiles failed: ' + err.message);
        resolve([]);
      });
    });
  }

  /**
   * 通过URI获取文件信息
   */
  static getFileInfoFromUri(uri: string): DocFileInfo | null {
    try {
      const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
      const stat = fileIo.statSync(file.fd);
      fileIo.closeSync(file.fd);

      const segments = uri.split('/');
      const fileName = segments[segments.length - 1] || 'unknown';
      const ext = fileName.includes('.') ? fileName.split('.').pop()?.toLowerCase() || '' : '';

      return {
        name: decodeURIComponent(fileName),
        path: uri,
        size: stat.size,
        mimeType: FileUtil.getMimeType(ext),
        uri: uri
      };
    } catch (err) {
      console.error('DocMaster', 'getFileInfoFromUri error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 读取文件为 ArrayBuffer
   */
  static async readFileAsArrayBuffer(uri: string): Promise<ArrayBuffer | null> {
    try {
      const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
      const stat = fileIo.statSync(file.fd);
      const buffer = new ArrayBuffer(stat.size);
      fileIo.readSync(file.fd, buffer);
      fileIo.closeSync(file.fd);
      return buffer;
    } catch (err) {
      console.error('DocMaster', 'readFileAsArrayBuffer error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 将 ArrayBuffer 写入临时沙箱文件，返回路径
   */
  static writeToTempFile(context: common.UIAbilityContext, data: ArrayBuffer, fileName: string): string | null {
    try {
      const tempPath = context.tempDir + '/' + fileName;
      const file = fileIo.openSync(tempPath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(file.fd, data);
      fileIo.closeSync(file.fd);
      return tempPath;
    } catch (err) {
      console.error('DocMaster', 'writeToTempFile error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 保存文件到用户选择的目录（系统保存对话框）
   */
  static async saveFile(context: common.UIAbilityContext, sourcePath: string, suggestName: string): Promise<boolean> {
    return new Promise((resolve) => {
      const docPicker = new picker.DocumentViewPicker(context);
      const saveOptions = new picker.DocumentSaveOptions();
      saveOptions.newFileNames = [suggestName];

      docPicker.save(saveOptions).then((uris: string[]) => {
        if (uris.length === 0) {
          resolve(false);
          return;
        }
        const destUri = uris[0];
        try {
          const srcFile = fileIo.openSync(sourcePath, fileIo.OpenMode.READ_ONLY);
          const destFile = fileIo.openSync(destUri, fileIo.OpenMode.WRITE_ONLY | fileIo.OpenMode.TRUNC);
          const stat = fileIo.statSync(srcFile.fd);
          const buffer = new ArrayBuffer(stat.size);
          fileIo.readSync(srcFile.fd, buffer);
          fileIo.writeSync(destFile.fd, buffer);
          fileIo.closeSync(srcFile.fd);
          fileIo.closeSync(destFile.fd);
          resolve(true);
        } catch (err) {
          console.error('DocMaster', 'saveFile copy error: ' + JSON.stringify(err));
          resolve(false);
        }
      }).catch((err: BusinessError) => {
        console.error('DocMaster', 'saveFile picker error: ' + err.message);
        resolve(false);
      });
    });
  }

  /**
   * 通过扩展名获取MIME类型
   */
  static getMimeType(ext: string): string {
    const mimeMap: Record<string, string> = {
      'pdf': 'application/pdf',
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'bmp': 'image/bmp',
      'webp': 'image/webp',
      'doc': 'application/msword',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'txt': 'text/plain'
    };
    return mimeMap[ext] || 'application/octet-stream';
  }

  /**
   * 生成带时间戳的输出文件名
   */
  static generateOutputName(prefix: string, ext: string = 'pdf'): string {
    const now = new Date();
    const ts = `${now.getFullYear()}${String(now.getMonth() + 1).padStart(2, '0')}${String(now.getDate()).padStart(2, '0')}_${String(now.getHours()).padStart(2, '0')}${String(now.getMinutes()).padStart(2, '0')}${String(now.getSeconds()).padStart(2, '0')}`;
    return `${prefix}_${ts}.${ext}`;
  }
}
