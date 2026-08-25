/**
 * 文档功能项数据模型
 */
export interface FeatureItem {
  id: string;
  title: string;
  description: string;
  icon: string;       // 使用 Unicode emoji 图标
  color: string;      // 功能卡片主色
  route: string;      // 跳转路由
  isNew?: boolean;    // 是否新功能标签
}

/**
 * 文件信息模型
 */
export interface DocFileInfo {
  name: string;
  path: string;
  size: number;       // bytes
  mimeType: string;
  uri: string;
}

/**
 * PDF 操作结果
 */
export interface PdfOperationResult {
  success: boolean;
  outputPath?: string;
  outputUri?: string;
  errorMsg?: string;
  pageCount?: number;
  fileSize?: number;
}

/**
 * PDF拆分范围
 */
export interface PdfPageRange {
  startPage: number;
  endPage: number;
}

/**
 * 水印配置
 */
export interface WatermarkConfig {
  text: string;
  fontSize: number;
  opacity: number;    // 0.0 ~ 1.0
  color: string;
  angle: number;      // 旋转角度
  position: WatermarkPosition;
}

export enum WatermarkPosition {
  CENTER = 'center',
  TILE = 'tile',
  TOP_LEFT = 'topLeft',
  TOP_RIGHT = 'topRight',
  BOTTOM_LEFT = 'bottomLeft',
  BOTTOM_RIGHT = 'bottomRight'
}

/**
 * 处理状态枚举
 */
export enum ProcessStatus {
  IDLE = 'idle',
  PROCESSING = 'processing',
  SUCCESS = 'success',
  FAILED = 'failed'
}

/**
 * 文件大小格式化
 */
export function formatFileSize(bytes: number): string {
  if (bytes < 1024) {
    return bytes + ' B';
  } else if (bytes < 1024 * 1024) {
    return (bytes / 1024).toFixed(1) + ' KB';
  } else {
    return (bytes / (1024 * 1024)).toFixed(1) + ' MB';
  }
}
