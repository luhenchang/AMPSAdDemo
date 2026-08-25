import { router } from '@kit.ArkUI';
import { FeatureItem } from '../model/DocModel';

// 功能列表数据
const FEATURE_LIST: FeatureItem[] = [
  {
    id: 'pdf_merge',
    title: 'PDF合并',
    description: '将多个PDF文件合并为一个',
    icon: '📄',
    color: '#EF4444',
    route: 'pages/PdfMergePage'
  },
  {
    id: 'pdf_split',
    title: 'PDF拆分',
    description: '按页码范围拆分PDF文件',
    icon: '✂️',
    color: '#F59E0B',
    route: 'pages/PdfSplitPage'
  },
  {
    id: 'img_to_pdf',
    title: '图片转PDF',
    description: '多张图片合成PDF文件',
    icon: '🖼️',
    color: '#10B981',
    route: 'pages/ImageToPdfPage',
    isNew: true
  },
  {
    id: 'pdf_to_img',
    title: 'PDF转图片',
    description: 'PDF每页导出为JPG/PNG',
    icon: '📷',
    color: '#06B6D4',
    route: 'pages/PdfToImagePage'
  },
  {
    id: 'pdf_sign',
    title: 'PDF签名',
    description: '在PDF上添加手写签名',
    icon: '✍️',
    color: '#8B5CF6',
    route: 'pages/PdfSignPage',
    isNew: true
  },
  {
    id: 'pdf_watermark',
    title: 'PDF水印',
    description: '为PDF文件添加文字水印',
    icon: '💧',
    color: '#EC4899',
    route: 'pages/PdfWatermarkPage'
  },
  {
    id: 'pdf_encrypt',
    title: 'PDF加密',
    description: '为PDF设置打开密码保护',
    icon: '🔒',
    color: '#F59E0B',
    route: 'pages/PdfEncryptPage'
  },
  {
    id: 'pdf_compress',
    title: 'PDF压缩',
    description: '压缩PDF减小文件体积',
    icon: '📦',
    color: '#06B6D4',
    route: 'pages/PdfCompressPage'
  },
  {
    id: 'pdf_rotate',
    title: 'PDF旋转',
    description: '旋转调整PDF页面方向',
    icon: '🔄',
    color: '#64748B',
    route: 'pages/PdfRotatePage'
  }
];

@Entry
@Component
struct Index {
  @State private searchText: string = '';
  @State private filteredFeatures: FeatureItem[] = FEATURE_LIST;

  onSearchChange(text: string) {
    this.searchText = text;
    if (text.trim() === '') {
      this.filteredFeatures = FEATURE_LIST;
    } else {
      this.filteredFeatures = FEATURE_LIST.filter(item =>
        item.title.includes(text) || item.description.includes(text)
      );
    }
  }

  navigateTo(route: string) {
    router.pushUrl({ url: route }).catch((err: Error) => {
      console.error('DocMaster', '导航失败: ' + err.message);
    });
  }

  build() {
    Column() {
      // 顶部标题区域
      this.HeaderView()

      // 搜索栏
      this.SearchBar()

      // 功能网格
      Scroll() {
        Column() {
          // 快捷入口：最常用三个
          this.QuickAccessRow()

          // 全部功能标题
          Row() {
            Text('全部功能')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.app_text_primary'))
            Blank()
            Text(`${this.filteredFeatures.length} 项`)
              .fontSize(13)
              .fontColor($r('app.color.app_text_secondary'))
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 8, bottom: 12 })

          // 功能网格 2列
          Grid() {
            ForEach(this.filteredFeatures, (item: FeatureItem) => {
              GridItem() {
                this.FeatureCard(item)
              }
            })
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(12)
          .rowsGap(12)
          .padding({ left: 16, right: 16, bottom: 20 })
          .width('100%')

          // 底部版权
          Text('© DocMaster · 数据完全本地存储')
            .fontSize(12)
            .fontColor($r('app.color.app_text_secondary'))
            .textAlign(TextAlign.Center)
            .width('100%')
            .padding({ bottom: 30, top: 8 })
        }
      }
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.app_surface'))
  }

  @Builder
  HeaderView() {
    Row() {
      Column({ space: 4 }) {
        Text('文档大师')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.app_text_primary'))
        Text('DocMaster · 纯本地处理，保护隐私')
          .fontSize(13)
          .fontColor($r('app.color.app_text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      // 图标
      Text('📂')
        .fontSize(36)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 56, bottom: 16 })
    .backgroundColor(Color.White)
  }

  @Builder
  SearchBar() {
    Row() {
      Text('🔍')
        .fontSize(16)
        .margin({ right: 8 })
      TextInput({ placeholder: '搜索功能...', text: this.searchText })
        .layoutWeight(1)
        .height(36)
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .border({ width: 0 })
        .onChange((val: string) => this.onSearchChange(val))
    }
    .width('100%')
    .height(48)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding({ left: 14, right: 14 })
    .margin({ left: 16, right: 16, top: 12, bottom: 4 })
    .shadow({ radius: 4, color: '#0A000000', offsetY: 1 })
  }

  @Builder
  QuickAccessRow() {
    Column() {
      Row() {
        Text('快捷使用')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.app_text_primary'))
        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 12 })

      Row({ space: 10 }) {
        ForEach(FEATURE_LIST.slice(0, 3), (item: FeatureItem) => {
          Column({ space: 8 }) {
            Text(item.icon)
              .fontSize(28)
              .width(56)
              .height(56)
              .textAlign(TextAlign.Center)
              .backgroundColor(item.color + '20')
              .borderRadius(16)
            Text(item.title)
              .fontSize(12)
              .fontColor($r('app.color.app_text_primary'))
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .padding({ top: 14, bottom: 14 })
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({ radius: 4, color: '#0A000000', offsetY: 2 })
          .onClick(() => this.navigateTo(item.route))
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 4 })
    }
  }

  @Builder
  FeatureCard(item: FeatureItem) {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column({ space: 10 }) {
        // 图标
        Text(item.icon)
          .fontSize(32)
          .width(56)
          .height(56)
          .textAlign(TextAlign.Center)
          .backgroundColor(item.color + '15')
          .borderRadius(14)

        // 文字
        Column({ space: 4 }) {
          Text(item.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.app_text_primary'))
          Text(item.description)
            .fontSize(11)
            .fontColor($r('app.color.app_text_secondary'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .padding(14)
      .width('100%')

      // NEW 标签
      if (item.isNew) {
        Text('NEW')
          .fontSize(9)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .padding({ left: 5, right: 5, top: 2, bottom: 2 })
          .backgroundColor('#EF4444')
          .borderRadius(4)
          .margin({ top: 8, right: 8 })
      }
    }
    .width('100%')
    .backgroundColor($r('app.color.app_card_bg'))
    .borderRadius(16)
    .shadow({ radius: 6, color: '#0F000000', offsetY: 2 })
    .onClick(() => this.navigateTo(item.route))
  }
}
