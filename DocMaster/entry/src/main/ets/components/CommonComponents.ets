import { DocFileInfo, formatFileSize } from '../model/DocModel';

/**
 * 通用页面顶部导航栏
 */
@Component
export struct PageHeader {
  title: string = '';
  onBack?: () => void;

  build() {
    Row() {
      // 返回按钮
      Text('←')
        .fontSize(22)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.app_text_primary'))
        .width(44)
        .height(44)
        .textAlign(TextAlign.Center)
        .onClick(() => {
          if (this.onBack) {
            this.onBack();
          }
        })

      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.app_text_primary'))
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ right: 44 })
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 8 })
    .backgroundColor(Color.White)
  }
}

/**
 * 已选文件列表项组件
 */
@Component
export struct FileListItem {
  fileInfo: DocFileInfo = { name: '', path: '', size: 0, mimeType: '', uri: '' };
  index: number = 0;
  showOrder: boolean = false;
  onRemove?: (index: number) => void;

  build() {
    Row({ space: 10 }) {
      // 序号（用于合并场景）
      if (this.showOrder) {
        Text(`${this.index + 1}`)
          .fontSize(12)
          .fontColor(Color.White)
          .width(22)
          .height(22)
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.app_primary'))
          .borderRadius(11)
      }

      // 文件图标
      Text('📄')
        .fontSize(22)

      // 文件名 + 大小
      Column({ space: 2 }) {
        Text(this.fileInfo.name)
          .fontSize(14)
          .fontColor($r('app.color.app_text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(formatFileSize(this.fileInfo.size))
          .fontSize(12)
          .fontColor($r('app.color.app_text_secondary'))
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 删除按钮
      Text('✕')
        .fontSize(14)
        .fontColor($r('app.color.app_text_secondary'))
        .width(32)
        .height(32)
        .textAlign(TextAlign.Center)
        .backgroundColor($r('app.color.app_surface'))
        .borderRadius(16)
        .onClick(() => {
          if (this.onRemove) {
            this.onRemove(this.index);
          }
        })
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 12, bottom: 12 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}

/**
 * 空状态组件（未选择文件时展示）
 */
@Component
export struct EmptyFileView {
  icon: string = '📂';
  hint: string = '点击下方按钮选择文件';

  build() {
    Column({ space: 12 }) {
      Text(this.icon)
        .fontSize(48)
      Text(this.hint)
        .fontSize(14)
        .fontColor($r('app.color.app_text_secondary'))
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height(140)
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.app_surface'))
    .borderRadius(16)
    .border({ width: 1.5, color: $r('app.color.app_divider'), style: BorderStyle.Dashed })
  }
}

/**
 * 主操作按钮
 */
@Component
export struct PrimaryButton {
  text: string = '开始处理';
  isLoading: boolean = false;
  disabled: boolean = false;
  icon: string = '';
  onTap?: () => void;

  build() {
    Row({ space: 8 }) {
      if (this.isLoading) {
        LoadingProgress()
          .width(20)
          .height(20)
          .color(Color.White)
      } else if (this.icon !== '') {
        Text(this.icon)
          .fontSize(18)
      }
      Text(this.isLoading ? '处理中...' : this.text)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
    }
    .width('100%')
    .height(52)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.disabled || this.isLoading ? '#94A3B8' : $r('app.color.app_primary'))
    .borderRadius(14)
    .shadow(this.disabled ? { radius: 0 } : { radius: 8, color: '#402563EB', offsetY: 4 })
    .onClick(() => {
      if (!this.disabled && !this.isLoading && this.onTap) {
        this.onTap();
      }
    })
  }
}

/**
 * 结果卡片（成功/失败展示）
 */
@Component
export struct ResultCard {
  success: boolean = true;
  message: string = '';
  outputFile: string = '';
  onSave?: () => void;
  onPreview?: () => void;

  build() {
    Column({ space: 14 }) {
      Row({ space: 8 }) {
        Text(this.success ? '✅' : '❌')
          .fontSize(22)
        Text(this.success ? '处理成功！' : '处理失败')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.success ? '#10B981' : '#EF4444')
      }

      if (this.message !== '') {
        Text(this.message)
          .fontSize(13)
          .fontColor($r('app.color.app_text_secondary'))
          .textAlign(TextAlign.Center)
          .width('100%')
      }

      if (this.success) {
        Row({ space: 10 }) {
          if (this.onPreview) {
            Button('预览')
              .layoutWeight(1)
              .height(44)
              .fontSize(14)
              .fontColor($r('app.color.app_primary'))
              .backgroundColor($r('app.color.app_primary_light'))
              .borderRadius(10)
              .onClick(() => this.onPreview?.())
          }
          if (this.onSave) {
            Button('保存到本地')
              .layoutWeight(1)
              .height(44)
              .fontSize(14)
              .fontColor(Color.White)
              .backgroundColor($r('app.color.app_primary'))
              .borderRadius(10)
              .onClick(() => this.onSave?.())
          }
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.success ? '#F0FDF4' : '#FEF2F2')
    .borderRadius(14)
    .border({ width: 1, color: this.success ? '#BBF7D0' : '#FECACA' })
  }
}
