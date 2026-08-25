import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { DocFileInfo, ProcessStatus, formatFileSize } from '../model/DocModel';
import { FileUtil } from '../utils/FileUtil';
import { PdfEngine } from '../utils/PdfEngine';
import { PageHeader, FileListItem, EmptyFileView, PrimaryButton, ResultCard } from '../components/CommonComponents';

@Entry
@Component
struct PdfMergePage {
  @State private fileList: DocFileInfo[] = [];
  @State private status: ProcessStatus = ProcessStatus.IDLE;
  @State private outputPath: string = '';
  @State private outputSize: number = 0;
  private context = getContext(this) as common.UIAbilityContext;

  async pickFiles() {
    const files = await FileUtil.pickFiles(this.context, ['.pdf']);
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
    this.outputPath = '';
  }

  moveUp(index: number) {
    if (index <= 0) return;
    const arr = [...this.fileList];
    const tmp = arr[index];
    arr[index] = arr[index - 1];
    arr[index - 1] = tmp;
    this.fileList = arr;
  }

  moveDown(index: number) {
    if (index >= this.fileList.length - 1) return;
    const arr = [...this.fileList];
    const tmp = arr[index];
    arr[index] = arr[index + 1];
    arr[index + 1] = tmp;
    this.fileList = arr;
  }

  async startMerge() {
    if (this.fileList.length < 2) {
      promptAction.showToast({ message: '请至少添加2个PDF文件', duration: 2000 });
      return;
    }

    this.status = ProcessStatus.PROCESSING;

    try {
      // 读取所有文件
      const buffers: ArrayBuffer[] = [];
      for (const file of this.fileList) {
        const buf = await FileUtil.readFileAsArrayBuffer(file.uri);
        if (!buf) {
          this.status = ProcessStatus.FAILED;
          promptAction.showToast({ message: `读取文件失败: ${file.name}`, duration: 2000 });
          return;
        }
        buffers.push(buf);
      }

      // 执行合并
      const mergedBuffer = PdfEngine.merge(buffers);
      if (!mergedBuffer) {
        this.status = ProcessStatus.FAILED;
        return;
      }

      // 写入临时文件
      const outputName = FileUtil.generateOutputName('merged');
      const outputPath = FileUtil.writeToTempFile(this.context, mergedBuffer, outputName);
      if (!outputPath) {
        this.status = ProcessStatus.FAILED;
        return;
      }

      this.outputPath = outputPath;
      this.outputSize = mergedBuffer.byteLength;
      this.status = ProcessStatus.SUCCESS;

      promptAction.showToast({ message: '合并成功！', duration: 1500 });
    } catch (err) {
      console.error('DocMaster', 'Merge error: ' + JSON.stringify(err));
      this.status = ProcessStatus.FAILED;
    }
  }

  async saveOutput() {
    if (!this.outputPath) return;
    const outputName = FileUtil.generateOutputName('merged');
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
      params: { filePath: this.outputPath, title: '合并预览' }
    });
  }

  build() {
    Column() {
      PageHeader({
        title: 'PDF合并',
        onBack: () => router.back()
      })

      Scroll() {
        Column({ space: 16 }) {
          // 提示说明
          Row({ space: 8 }) {
            Text('💡')
              .fontSize(14)
            Text('选择多个PDF文件，可拖动调整顺序，最后合并为一个文件')
              .fontSize(13)
              .fontColor($r('app.color.app_text_secondary'))
              .layoutWeight(1)
          }
          .width('100%')
          .padding(12)
          .backgroundColor($r('app.color.app_primary_light'))
          .borderRadius(10)

          // 文件列表区域
          Column({ space: 8 }) {
            Row() {
              Text('已选文件')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.app_text_primary'))
              Blank()
              if (this.fileList.length > 0) {
                Text(`共 ${this.fileList.length} 个`)
                  .fontSize(13)
                  .fontColor($r('app.color.app_text_secondary'))
              }
            }
            .width('100%')

            if (this.fileList.length === 0) {
              EmptyFileView({
                icon: '📄',
                hint: '点击下方按钮添加PDF文件'
              })
            } else {
              ForEach(this.fileList, (item: DocFileInfo, index: number) => {
                Row({ space: 0 }) {
                  // 文件项
                  FileListItem({
                    fileInfo: item,
                    index: index,
                    showOrder: true,
                    onRemove: (idx: number) => this.removeFile(idx)
                  })
                  .layoutWeight(1)

                  // 上下移动按钮
                  Column({ space: 4 }) {
                    Text('▲')
                      .fontSize(12)
                      .fontColor(index === 0 ? '#CBD5E1' : $r('app.color.app_primary'))
                      .width(28)
                      .height(28)
                      .textAlign(TextAlign.Center)
                      .backgroundColor($r('app.color.app_surface'))
                      .borderRadius(6)
                      .onClick(() => this.moveUp(index))
                    Text('▼')
                      .fontSize(12)
                      .fontColor(index === this.fileList.length - 1 ? '#CBD5E1' : $r('app.color.app_primary'))
                      .width(28)
                      .height(28)
                      .textAlign(TextAlign.Center)
                      .backgroundColor($r('app.color.app_surface'))
                      .borderRadius(6)
                      .onClick(() => this.moveDown(index))
                  }
                  .margin({ left: 6 })
                }
                .width('100%')
              })
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(16)

          // 添加文件按钮
          Row({ space: 8 }) {
            Text('➕')
              .fontSize(16)
            Text('添加PDF文件')
              .fontSize(15)
              .fontColor($r('app.color.app_primary'))
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(48)
          .justifyContent(FlexAlign.Center)
          .border({ width: 1.5, color: $r('app.color.app_primary'), style: BorderStyle.Dashed })
          .borderRadius(12)
          .onClick(() => this.pickFiles())

          // 合并信息预览（已选文件时）
          if (this.fileList.length >= 2) {
            Column({ space: 6 }) {
              Text('合并信息')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.app_text_primary'))
              Row() {
                Text('文件数量')
                  .fontSize(13)
                  .fontColor($r('app.color.app_text_secondary'))
                Blank()
                Text(`${this.fileList.length} 个 PDF`)
                  .fontSize(13)
                  .fontColor($r('app.color.app_text_primary'))
              }
              .width('100%')
              Row() {
                Text('预计大小')
                  .fontSize(13)
                  .fontColor($r('app.color.app_text_secondary'))
                Blank()
                Text('≈ ' + formatFileSize(this.fileList.reduce((acc, f) => acc + f.size, 0)))
                  .fontSize(13)
                  .fontColor($r('app.color.app_text_primary'))
              }
              .width('100%')
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(14)
          }

          // 处理结果
          if (this.status === ProcessStatus.SUCCESS) {
            ResultCard({
              success: true,
              message: `合并成功，输出文件 ${formatFileSize(this.outputSize)}`,
              outputFile: this.outputPath,
              onSave: () => this.saveOutput(),
              onPreview: () => this.previewOutput()
            })
          } else if (this.status === ProcessStatus.FAILED) {
            ResultCard({
              success: false,
              message: '合并失败，请检查PDF文件是否损坏'
            })
          }

          // 操作按钮
          PrimaryButton({
            text: '开始合并',
            icon: '📄',
            isLoading: this.status === ProcessStatus.PROCESSING,
            disabled: this.fileList.length < 2,
            onTap: () => this.startMerge()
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
