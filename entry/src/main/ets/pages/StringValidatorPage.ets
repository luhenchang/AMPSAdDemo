import { ComponentContent, router, TextModifier } from '@kit.ArkUI'
import { StringValidator, ValidateRule, ValidateResult } from '../utils/StringValidator'

interface ValidatorRuleItem {
  name: string
  description: string
  validator: (input: string) => boolean
}
class OverTextModifier extends TextModifier{
  applyNormalAttribute(instance: TextAttribute): void {
    instance.overlay("覆盖").backgroundColor(Color.Red)
  }
}
@Entry
@Component
struct StringValidatorPage {
  @State inputText: string = ''
  @State selectedRuleIndex: number = 0
  @State singleResultText: string = ''
  @State singleResultPassed: boolean = false
  @State showSingleResult: boolean = false
  @State batchResults: ValidateResult[] = []
  textOverModifier = new OverTextModifier()
  @Builder
  myOverlay() {
  Text('overlay').fontColor(Color.Red)
  }
  aboutToAppear(): void {
  }
  private validatorRules: ValidatorRuleItem[] = [
    { name: 'isEmpty', description: '空值校验', validator: (input: string) => StringValidator.isEmpty(input) },
    { name: 'isNotEmpty', description: '非空校验', validator: (input: string) => StringValidator.isNotEmpty(input) },
    { name: 'isEmail', description: '邮箱格式校验', validator: (input: string) => StringValidator.isEmail(input) },
    { name: 'isPhoneNumber', description: '手机号校验(中国大陆)', validator: (input: string) => StringValidator.isPhoneNumber(input) },
    { name: 'isUrl', description: 'URL格式校验', validator: (input: string) => StringValidator.isUrl(input) },
    { name: 'isNumeric', description: '纯数字校验', validator: (input: string) => StringValidator.isNumeric(input) },
    { name: 'isAlpha', description: '纯字母校验', validator: (input: string) => StringValidator.isAlpha(input) },
    { name: 'isAlphanumeric', description: '字母数字混合校验', validator: (input: string) => StringValidator.isAlphanumeric(input) },
    { name: 'isIdCard', description: '身份证号校验(18位)', validator: (input: string) => StringValidator.isIdCard(input) },
    { name: 'isLengthInRange', description: '长度范围校验(2-20)', validator: (input: string) => StringValidator.isLengthInRange(input, 2, 20) },
    { name: 'containsChinese', description: '中文字符检测', validator: (input: string) => StringValidator.containsChinese(input) }
  ]

  private doSingleValidate(): void {
    const ruleItem: ValidatorRuleItem = this.validatorRules[this.selectedRuleIndex]
    const passed: boolean = ruleItem.validator(this.inputText)
    this.singleResultPassed = passed
    this.singleResultText = passed ? '✓ 校验通过' : '✗ 校验不通过'
    this.showSingleResult = true
  }

  private doBatchValidate(): void {
    const rules: ValidateRule[] = this.validatorRules.map((item: ValidatorRuleItem): ValidateRule => {
      return { name: item.name, validator: item.validator, message: item.description + '未通过' }
    })
    this.batchResults = StringValidator.validate(this.inputText, rules)
  }

  build() {
    Column() {
      // Top bar
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor(Color.White)
          .onClick(() => {
            router.back()
          })
        Blank()
        Text('字符串校验工具')
          .fontSize(18)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('< 返回')
          .fontSize(16)
          .fontColor(Color.Transparent)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#007DFF')
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: 16 }) {
          // Input area
          Column({ space: 8 }) {
            Text('请输入待校验字符串：')
              .fontSize(14)
              .fontColor('#333333')
              .width('100%')
              .attributeModifier(this.textOverModifier)
            TextInput({ placeholder: '请输入内容...', text: this.inputText })
              .width('100%')
              .height(44)
              .type(InputType.Normal)
              .onChange((value: string) => {
                this.inputText = value
                this.showSingleResult = false
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)

          // Validator type selection list
          Column({ space: 8 }) {
            Text('选择校验类型：')
              .fontSize(14)
              .fontColor('#333333')
              .width('100%')
            List({ space: 4 }) {
              ForEach(this.validatorRules, (item: ValidatorRuleItem, index: number) => {
                ListItem() {
                  Row() {
                    Text(item.description)
                      .fontSize(14)
                      .fontColor(this.selectedRuleIndex === index ? '#FFFFFF' : '#333333')
                    Blank()
                    Text(item.name)
                      .fontSize(12)
                      .fontColor(this.selectedRuleIndex === index ? '#FFFFFF' : '#999999')
                  }
                  .width('100%')
                  .padding(12)
                  .borderRadius(6)
                  .backgroundColor(this.selectedRuleIndex === index ? '#007DFF' : '#F5F5F5')
                }
                .onClick(() => {
                  this.selectedRuleIndex = index
                  this.showSingleResult = false
                })
              }, (item: ValidatorRuleItem, index: number) => `${index}_${item.name}`)
            }
            .width('100%')
            .height(360)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)

          // Single validation button and result
          Column({ space: 12 }) {
            Button('执行校验')
              .width('100%')
              .height(44)
              .fontSize(16)
              .backgroundColor('#007DFF')
              .onClick(() => {
                this.doSingleValidate()
              })

            if (this.showSingleResult) {
              Row({ space: 8 }) {
                Text(this.singleResultText)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.singleResultPassed ? '#4CAF50' : '#F44336')
              }
              .width('100%')
              .padding(12)
              .borderRadius(6)
              .backgroundColor(this.singleResultPassed ? '#E8F5E9' : '#FFEBEE')
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)

          // Batch validation section
          Column({ space: 12 }) {
            Text('批量校验：')
              .fontSize(14)
              .fontColor('#333333')
              .width('100%')

            Button('执行全部校验')
              .width('100%')
              .height(44)
              .fontSize(16)
              .backgroundColor('#FF9800')
              .onClick(() => {
                this.doBatchValidate()
              })

            if (this.batchResults.length > 0) {
              List({ space: 6 }) {
                ForEach(this.batchResults, (result: ValidateResult, index: number) => {
                  ListItem() {
                    Row({ space: 8 }) {
                      Text(result.passed ? '✓' : '✗')
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(result.passed ? '#4CAF50' : '#F44336')
                      Text(result.ruleName)
                        .fontSize(14)
                        .fontColor('#333333')
                      Blank()
                      Text(result.passed ? '通过' : result.message)
                        .fontSize(12)
                        .fontColor(result.passed ? '#4CAF50' : '#F44336')
                    }
                    .width('100%')
                    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                    .borderRadius(4)
                    .backgroundColor(result.passed ? '#E8F5E9' : '#FFEBEE')
                  }
                }, (result: ValidateResult, index: number) => `${index}_${result.ruleName}`)
              }
              .width('100%')
              .height(300)
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(8)
        }
        .padding(16)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F0F0F0')
  }
}
