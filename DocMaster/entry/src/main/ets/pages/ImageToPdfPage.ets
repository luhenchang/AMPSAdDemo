import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { image } from '@kit.ImageKit';
import { DocFileInfo, ProcessStatus, formatFileSize } from '../model/DocModel';
import { FileUtil } from '../utils/FileUtil';
import { PdfEngine } from '../utils/PdfEngine';
import { PageHeader, FileListItem, EmptyFileView, PrimaryButton, ResultCard } from '../components/CommonComponents';

@Entry
@Component
struct ImageToPdfPage {
  @State private fileList: DocFileInfo[] = [];
  @State private status: ProcessStatus = ProcessStatus.IDLE;
  @State private outputPath: string = '';
  @State private outputSize: number = 0;
  @State private pageSize: string = 'A4';
  @State private imageQuality: number = 90;
  private context = getContext(this) as common.UIAbilityContext;

  async pickImages() {
    const files = await FileUtil.pickFiles(this.context, ['.jpg', '.jpeg', '.png', '.bmp', '.webp']);
    if (files.length > 0) {
      this.fileList = [...this.fileList, ...files];
      this.status = ProcessStatus.IDLE;
      this.outputPath = '';
    }
  }

  removeFile(index: number) {
    const newList = [...this.fileList];
    newList.splice(index, 1);
    this.fileList = newList;
    this.status = ProcessStatus.IDLE;
  }

  async startConvert() {
    if (this.fileList.length === 0) {
      promptAction.showToast({ message: '请先添加图片文件', duration: 2000 });
      return;
    }

    this.status = ProcessStatus.PROCESSING;

    try {
      const imageDataList: { buffer: ArrayBuffer, width: number, height: number, isJpeg: boolean }[] = [];

      for (const file of this.fileList) {
        const buf = await FileUtil.readFileAsArrayBuffer(file.uri);
        if (!buf) {
          this.status = ProcessStatus.FAILED;
          promptAction.showToast({ message: `读取图片失败: ${file.name}`, duration: 2000 });
          return;
        }

        // 使用 ImageKit 获取图片尺寸
        const imageSource = image.createImageSource(buf);
        const info = await imageSource.getImageInfo();
        imageSource.release();

        const isJpeg = file.name.toLowerCase().endsWith('.jpg') || file.name.toLowerCase().endsWith('.jpeg');
        imageDataList.push({
          buffer: buf,
          width: info.size.width,
          height: info.size.height,
          isJpeg
        });
      }

      // 生成 PDF
      const pdfBuffer = PdfEngine.imagesToPdf(imageDataList);
      if (!pdfBuffer) {
        this.status = ProcessStatus.FAILED;
        return;
      }

      const outputName = FileUtil.generateOutputName('images_to_pdf');
      const outputPath = FileUtil.writeToTempFile(this.context, pdfBuffer, outputName);
      if (!outputPath) {
        this.status = ProcessStatus.FAILED;
        return;
      }

      this.outputPath = outputPath;
      this.outputSize = pdfBuffer.byteLength;
      this.status = ProcessStatus.SUCCESS;
    } catch (err) {
      console.error('DocMaster', 'ImageToPdf error: ' + JSON.stringify(err));
      this.status = ProcessStatus.FAILED;
    }
  }

  async saveOutput() {
    if (!this.outputPath) return;
    const outputName = FileUtil.generateOutputName('images_to_pdf');
    const saved = await FileUtil.saveFile(this.context, this.outputPath, outputName);
    promptAction.showToast({
      message: saved ? '已保存到本地' : '保存失败，请重试',
      duration: 2000
    });
  }

  previewOutput() {
    if (!this.outputPath) return;
    router.pushUrl({
      url: 'pages/PdfViewerPage',
      params: { filePath: this.outputPath, title: 'PDF预览' }
    });
  }

  build() {
    Column() {
      PageHeader({
        title: '图片转PDF',
        onBack: () => router.back()
      })

      Scroll() {
        Column({ space: 16 }) {
          // 提示说明
          Row({ space: 8 }) {
            Text('💡')
              .fontSize(14)
            Text('支持 JPG/PNG/BMP/WebP 格式，多张图片按顺序合成一个PDF')
              .fontSize(13)
              .fontColor($r('app.color.app_text_secondary'))
              .layoutWeight(1)
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#ECFDF5')
          .borderRadius(10)

          // 设置选项
          Column({ space: 12 }) {
            Text('转换设置')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.app_text_primary'))

            // 页面尺寸
            Row() {
              Text('页面尺寸')
                .fontSize(14)
                .fontColor($r('app.color.app_text_primary'))
                .layoutWeight(1)
              Row({ space: 8 }) {
                ForEach(['A4', '原图', 'A3'], (size: string) => {
                  Text(size)
                    .fontSize(13)
                    .fontColor(this.pageSize === size ? Color.White : $r('app.color.app_primary'))
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .backgroundColor(this.pageSize === size ? $r('app.color.app_primary') : $r('app.color.app_primary_light'))
                    .borderRadius(8)
                    .onClick(() => { this.pageSize = size; })
                })
              }
            }
            .width('100%')

            // 图片质量
            Row() {
              Text('图片质量')
                .fontSize(14)
                .fontColor($r('app.color.app_text_primary'))
              Blank()
              Text(`${this.imageQuality}%`)
                .fontSize(14)
                .fontColor($r('app.color.app_primary'))
                .fontWeight(FontWeight.Bold)
            }
            .width('100%')

            Slider({
              value: this.imageQuality,
              min: 50,
              max: 100,
              step: 5
            })
              .width('100%')
              .trackColor($r('app.color.app_divider'))
              .selectedColor($r('app.color.app_primary'))
              .onChange((val: number) => { this.imageQuality = Math.round(val); })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(16)

          // 图片列表
          Column({ space: 8 }) {
            Row() {
              Text('已选图片')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.app_text_primary'))
              Blank()
              if (this.fileList.length > 0) {
                Text(`共 ${this.fileList.length} 张`)
                  .fontSize(13)
                  .fontColor($r('app.color.app_text_secondary'))
              }
            }
            .width('100%')

            if (this.fileList.length === 0) {
              EmptyFileView({
                icon: '🖼️',
                hint: '点击下方按钮添加图片'
              })
            } else {
              ForEach(this.fileList, (item: DocFileInfo, index: number) => {
                FileListItem({
                  fileInfo: item,
                  index: index,
                  showOrder: true,
                  onRemove: (idx: number) => this.removeFile(idx)
                })
              })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(16)

          // 添加图片按钮
          Row({ space: 8 }) {
            Text('➕')
              .fontSize(16)
            Text('添加图片')
              .fontSize(15)
              .fontColor('#10B981')
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(48)
          .justifyContent(FlexAlign.Center)
          .border({ width: 1.5, color: '#10B981', style: BorderStyle.Dashed })
          .borderRadius(12)
          .onClick(() => this.pickImages())

          // 结果展示
          if (this.status === ProcessStatus.SUCCESS) {
            ResultCard({
              success: true,
              message: `转换完成，输出 ${formatFileSize(this.outputSize)}，共 ${this.fileList.length} 页`,
              outputFile: this.outputPath,
              onSave: () => this.saveOutput(),
              onPreview: () => this.previewOutput()
            })
          } else if (this.status === ProcessStatus.FAILED) {
            ResultCard({
              success: false,
              message: '转换失败，请检查图片格式是否支持'
            })
          }

          // 操作按钮
          PrimaryButton({
            text: '开始转换',
            icon: '🔄',
            isLoading: this.status === ProcessStatus.PROCESSING,
            disabled: this.fileList.length === 0,
            onTap: () => this.startConvert()
          })
        }
        .padding({ left: 16, right: 16, top: 16, bottom: 40 })
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.app_surface'))
  }
}
