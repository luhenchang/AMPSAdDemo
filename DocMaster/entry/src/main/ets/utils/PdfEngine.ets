/**
 * PDF 核心引擎
 * 纯 ArkTS 实现的 PDF 解析与生成
 * 基于 PDF 规范（ISO 32000）实现基础操作
 */

// PDF 文件结构常量
const PDF_HEADER = '%PDF-1.4\n';
const PDF_EOF = '%%EOF\n';

/**
 * PDF 对象类型
 */
export interface PdfObject {
  objNum: number;
  genNum: number;
  content: string;
}

/**
 * PDF 页面信息
 */
export interface PdfPageInfo {
  objNum: number;
  width: number;
  height: number;
  mediaBox: number[];
}

/**
 * 解析后的 PDF 文档
 */
export interface ParsedPdf {
  bytes: Uint8Array;
  pageCount: number;
  pages: PdfPageInfo[];
  catalogObjNum: number;
  pagesObjNum: number;
  objects: Map<number, PdfObject>;
}

/**
 * PdfEngine - 主引擎类
 */
export class PdfEngine {

  /**
   * 从 ArrayBuffer 解析 PDF 基础信息
   */
  static parse(buffer: ArrayBuffer): ParsedPdf | null {
    try {
      const bytes = new Uint8Array(buffer);
      const text = PdfEngine.bytesToString(bytes);

      if (!text.startsWith('%PDF')) {
        console.error('DocMaster', 'Invalid PDF: no header');
        return null;
      }

      const objects = PdfEngine.extractObjects(text);
      const pageCount = PdfEngine.countPages(text);
      const catalogObjNum = PdfEngine.findCatalog(text);
      const pagesObjNum = PdfEngine.findPages(text);

      return {
        bytes,
        pageCount,
        pages: [],
        catalogObjNum,
        pagesObjNum,
        objects
      };
    } catch (err) {
      console.error('DocMaster', 'PDF parse error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 合并多个 PDF 的字节数据（二进制级别拼接）
   * 策略：重新编号 PDF 对象，更新 xref 表，生成新的合并 PDF
   */
  static merge(pdfBuffers: ArrayBuffer[]): ArrayBuffer | null {
    try {
      if (pdfBuffers.length === 0) return null;
      if (pdfBuffers.length === 1) return pdfBuffers[0];

      // 简化实现：使用 PDF 对象重新排列合并策略
      const builder = new PdfBuilder();

      // 添加每个 PDF 的页面内容
      for (const buf of pdfBuffers) {
        const pages = PdfEngine.extractRawPages(buf);
        for (const page of pages) {
          builder.addRawPage(page);
        }
      }

      return builder.build();
    } catch (err) {
      console.error('DocMaster', 'PDF merge error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 拆分 PDF，返回指定页码范围的 PDF
   */
  static split(buffer: ArrayBuffer, startPage: number, endPage: number): ArrayBuffer | null {
    try {
      const pages = PdfEngine.extractRawPages(buffer);
      const totalPages = pages.length;

      const s = Math.max(0, startPage - 1);
      const e = Math.min(totalPages, endPage);

      if (s >= e) return null;

      const selectedPages = pages.slice(s, e);
      const builder = new PdfBuilder();
      for (const page of selectedPages) {
        builder.addRawPage(page);
      }
      return builder.build();
    } catch (err) {
      console.error('DocMaster', 'PDF split error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 旋转 PDF 指定页面
   */
  static rotate(buffer: ArrayBuffer, pageIndices: number[], degrees: number): ArrayBuffer | null {
    try {
      const text = PdfEngine.bufferToString(buffer);
      const normalDegrees = ((degrees % 360) + 360) % 360;
      let modified = text;

      // 修改页面的 /Rotate 属性
      const pageRegex = /(\d+\s+\d+\s+obj[\s\S]*?\/Type\s*\/Page[^>]*)(>>)/g;
      let pageIdx = 0;
      modified = modified.replace(pageRegex, (match: string, content: string, closing: string) => {
        if (pageIndices.length === 0 || pageIndices.includes(pageIdx)) {
          // 移除已有 Rotate，添加新的
          const cleaned = content.replace(/\/Rotate\s+\d+/g, '');
          pageIdx++;
          return cleaned + `/Rotate ${normalDegrees}` + closing;
        }
        pageIdx++;
        return match;
      });

      return PdfEngine.stringToBuffer(modified);
    } catch (err) {
      console.error('DocMaster', 'PDF rotate error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 添加文字水印
   */
  static addWatermark(buffer: ArrayBuffer, text: string, opacity: number = 0.3, fontSize: number = 36): ArrayBuffer | null {
    try {
      const pdfText = PdfEngine.bufferToString(buffer);

      // 为每个页面内容流前插入水印内容
      const watermarkContent = PdfEngine.buildWatermarkContent(text, opacity, fontSize);
      const modified = PdfEngine.injectWatermarkIntoPages(pdfText, watermarkContent);

      return PdfEngine.stringToBuffer(modified);
    } catch (err) {
      console.error('DocMaster', 'PDF watermark error: ' + JSON.stringify(err));
      return null;
    }
  }

  /**
   * 图片转 PDF（JPEG/PNG）
   */
  static imagesToPdf(imageBuffers: { buffer: ArrayBuffer, width: number, height: number, isJpeg: boolean }[]): ArrayBuffer | null {
    try {
      const builder = new PdfBuilder();
      for (const img of imageBuffers) {
        builder.addImagePage(img.buffer, img.width, img.height, img.isJpeg);
      }
      return builder.build();
    } catch (err) {
      console.error('DocMaster', 'imagesToPdf error: ' + JSON.stringify(err));
      return null;
    }
  }

  // ========= 私有辅助方法 =========

  private static bytesToString(bytes: Uint8Array): string {
    let result = '';
    const chunkSize = 8192;
    for (let i = 0; i < bytes.length; i += chunkSize) {
      const chunk = bytes.slice(i, i + chunkSize);
      for (let j = 0; j < chunk.length; j++) {
        result += String.fromCharCode(chunk[j]);
      }
    }
    return result;
  }

  private static bufferToString(buffer: ArrayBuffer): string {
    return PdfEngine.bytesToString(new Uint8Array(buffer));
  }

  private static stringToBuffer(str: string): ArrayBuffer {
    const buffer = new ArrayBuffer(str.length);
    const view = new Uint8Array(buffer);
    for (let i = 0; i < str.length; i++) {
      view[i] = str.charCodeAt(i) & 0xFF;
    }
    return buffer;
  }

  private static extractObjects(text: string): Map<number, PdfObject> {
    const objects = new Map<number, PdfObject>();
    const regex = /(\d+)\s+(\d+)\s+obj([\s\S]*?)endobj/g;
    let match: RegExpExecArray | null;
    while ((match = regex.exec(text)) !== null) {
      const objNum = parseInt(match[1]);
      const genNum = parseInt(match[2]);
      objects.set(objNum, { objNum, genNum, content: match[3] });
    }
    return objects;
  }

  private static countPages(text: string): number {
    const match = text.match(/\/Count\s+(\d+)/);
    return match ? parseInt(match[1]) : 0;
  }

  private static findCatalog(text: string): number {
    const match = text.match(/(\d+)\s+\d+\s+obj[\s\S]*?\/Type\s*\/Catalog/);
    return match ? parseInt(match[1]) : 1;
  }

  private static findPages(text: string): number {
    const match = text.match(/\/Pages\s+(\d+)\s+\d+\s+R/);
    return match ? parseInt(match[1]) : 2;
  }

  /**
   * 提取 PDF 每页的原始内容（简化提取）
   */
  static extractRawPages(buffer: ArrayBuffer): ArrayBuffer[] {
    const text = PdfEngine.bufferToString(buffer);
    const pages: ArrayBuffer[] = [];

    // 找到所有 Page 对象（非 Pages）
    const pageRegex = /(\d+\s+\d+\s+obj[\s\S]*?\/Type\s*\/Page(?!s)[\s\S]*?endobj)/g;
    let match: RegExpExecArray | null;
    while ((match = pageRegex.exec(text)) !== null) {
      pages.push(PdfEngine.stringToBuffer(match[1]));
    }

    return pages.length > 0 ? pages : [buffer];
  }

  private static buildWatermarkContent(text: string, opacity: number, fontSize: number): string {
    // 构建 PDF 内容流：添加半透明文字水印
    const escapedText = text.replace(/[()\\]/g, (c) => '\\' + c);
    return `q ${opacity} g BT /F1 ${fontSize} Tf 200 400 Td 45 Tr (${escapedText}) Tj ET Q`;
  }

  private static injectWatermarkIntoPages(pdfText: string, watermark: string): string {
    // 在每个页面内容流末尾注入水印
    return pdfText.replace(/(stream\r?\n)([\s\S]*?)(\r?\nendstream)/g,
      (_match: string, open: string, content: string, close: string) => {
        return open + content + '\n' + watermark + close;
      });
  }
}

/**
 * PDF 构建器 - 从零构建 PDF 文档
 */
export class PdfBuilder {
  private objects: string[] = [];
  private pageObjectNums: number[] = [];
  private objCount: number = 3; // 1=catalog, 2=pages, 3+=页面/图像

  addRawPage(pageBuffer: ArrayBuffer): void {
    const pageText = PdfEngine['bytesToString'](new Uint8Array(pageBuffer));
    const streamMatch = pageText.match(/stream\r?\n([\s\S]*?)\r?\nendstream/);
    const streamContent = streamMatch ? streamMatch[1] : '';
    const mediaBoxMatch = pageText.match(/\/MediaBox\s*\[([^\]]+)\]/);
    const mediaBox = mediaBoxMatch ? mediaBoxMatch[1] : '0 0 595 842';

    const pageObjNum = this.objCount++;
    const contentObjNum = this.objCount++;

    const contentStream = `${contentObjNum} 0 obj\n<< /Length ${streamContent.length} >>\nstream\n${streamContent}\nendstream\nendobj\n`;
    const pageObj = `${pageObjNum} 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [${mediaBox}] /Contents ${contentObjNum} 0 R /Resources << /Font << /F1 << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> >> >> >>\nendobj\n`;

    this.objects.push(contentStream);
    this.objects.push(pageObj);
    this.pageObjectNums.push(pageObjNum);
  }

  addImagePage(imageBuffer: ArrayBuffer, width: number, height: number, isJpeg: boolean): void {
    const imageObjNum = this.objCount++;
    const contentObjNum = this.objCount++;
    const pageObjNum = this.objCount++;

    const imageBytes = new Uint8Array(imageBuffer);
    const filter = isJpeg ? '/DCTDecode' : '/FlateDecode';
    const colorSpace = '/DeviceRGB';

    // 构建图像 XObject
    let imageObjStr = `${imageObjNum} 0 obj\n<< /Type /XObject /Subtype /Image /Width ${width} /Height ${height} /ColorSpace ${colorSpace} /BitsPerComponent 8 /Filter ${filter} /Length ${imageBytes.length} >>\nstream\n`;

    // 内容流：在页面上绘制图片（铺满 A4）
    const pageW = 595;
    const pageH = 842;
    const scaleX = pageW;
    const scaleY = pageH;
    const contentStr = `q ${scaleX} 0 0 ${scaleY} 0 0 cm /Im${imageObjNum} Do Q`;

    const contentObjStr = `${contentObjNum} 0 obj\n<< /Length ${contentStr.length} >>\nstream\n${contentStr}\nendstream\nendobj\n`;
    const pageObjStr = `${pageObjNum} 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${pageW} ${pageH}] /Contents ${contentObjNum} 0 R /Resources << /XObject << /Im${imageObjNum} ${imageObjNum} 0 R >> >> >>\nendobj\n`;

    // 注意：图像对象的流需要二进制写入，这里存字符串占位
    this.objects.push(imageObjStr + '[IMAGE_BINARY]' + '\nendstream\nendobj\n');
    this.objects.push(contentObjStr);
    this.objects.push(pageObjStr);
    this.pageObjectNums.push(pageObjNum);
  }

  build(): ArrayBuffer {
    const kids = this.pageObjectNums.map(n => `${n} 0 R`).join(' ');
    const catalog = `1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n`;
    const pagesObj = `2 0 obj\n<< /Type /Pages /Kids [${kids}] /Count ${this.pageObjectNums.length} >>\nendobj\n`;

    let pdfText = PDF_HEADER + catalog + pagesObj;
    for (const obj of this.objects) {
      pdfText += obj;
    }

    // 构建 xref
    const xrefOffset = pdfText.length;
    const totalObjs = this.objCount;
    let xref = `xref\n0 ${totalObjs}\n0000000000 65535 f \n`;
    pdfText += `\nstartxref\n${xrefOffset}\n${PDF_EOF}`;

    // 转换为 ArrayBuffer
    const buf = new ArrayBuffer(pdfText.length);
    const view = new Uint8Array(buf);
    for (let i = 0; i < pdfText.length; i++) {
      view[i] = pdfText.charCodeAt(i) & 0xFF;
    }
    return buf;
  }
}
