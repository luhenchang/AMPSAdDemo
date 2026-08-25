/**
 * String validation utility for HarmonyOS ArkTS
 * Provides common string validation static methods
 */

export interface ValidateRule {
  name: string
  validator: (input: string) => boolean
  message: string
}

export interface ValidateResult {
  ruleName: string
  passed: boolean
  message: string
}

export class StringValidator {
  /**
   * Check if input is empty or whitespace-only
   */
  static isEmpty(input: string): boolean {
    return input === null || input === undefined || input.trim().length === 0
  }

  /**
   * Check if input is not empty and not whitespace-only
   */
  static isNotEmpty(input: string): boolean {
    return !StringValidator.isEmpty(input)
  }

  /**
   * Check if input is a valid email format
   * Format: username@domain.tld, tld must be 2+ chars
   */
  static isEmail(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    const emailRegex: RegExp = /^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$/
    return emailRegex.test(input)
  }

  /**
   * Check if input is a valid Chinese mainland phone number
   * Format: starts with 1, second digit 3-9, total 11 digits
   */
  static isPhoneNumber(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    const phoneRegex: RegExp = /^1[3-9]\d{9}$/
    return phoneRegex.test(input)
  }

  /**
   * Check if input is a valid URL (must start with http:// or https://)
   */
  static isUrl(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    const urlRegex: RegExp = /^https?:\/\/.+/i
    return urlRegex.test(input)
  }

  /**
   * Check if input contains only numeric digits (0-9), non-empty
   */
  static isNumeric(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    const numericRegex: RegExp = /^\d+$/
    return numericRegex.test(input)
  }

  /**
   * Check if input contains only English letters (a-z, A-Z), non-empty
   */
  static isAlpha(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    const alphaRegex: RegExp = /^[a-zA-Z]+$/
    return alphaRegex.test(input)
  }

  /**
   * Check if input contains only English letters and digits, non-empty
   * Special characters and spaces are not allowed
   */
  static isAlphanumeric(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    const alphanumericRegex: RegExp = /^[a-zA-Z0-9]+$/
    return alphanumericRegex.test(input)
  }

  /**
   * Check if input is a valid 18-digit Chinese ID card number
   * Validates both format (17 digits + digit/X/x) and checksum
   */
  static isIdCard(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    // Format check: 17 digits + last digit (0-9 or X/x)
    const idCardRegex: RegExp = /^\d{17}[\dXx]$/
    if (!idCardRegex.test(input)) {
      return false
    }
    // Checksum verification using weighted algorithm
    const weights: number[] = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    const checksumChars: string[] = ['1', '0', 'X', '9', '8', '7', '6', '5', '4', '3', '2']
    let sum: number = 0
    for (let i = 0; i < 17; i++) {
      sum += parseInt(input.charAt(i)) * weights[i]
    }
    const mod: number = sum % 11
    const expectedChar: string = checksumChars[mod]
    const actualChar: string = input.charAt(17).toUpperCase()
    return actualChar === expectedChar
  }

  /**
   * Check if input length is within the specified range (inclusive)
   */
  static isLengthInRange(input: string, min: number, max: number): boolean {
    if (input === null || input === undefined) {
      return false
    }
    const len: number = input.length
    return len >= min && len <= max
  }

  /**
   * Check if input contains at least one Chinese character
   * Unicode range: \u4e00-\u9fa5
   */
  static containsChinese(input: string): boolean {
    if (StringValidator.isEmpty(input)) {
      return false
    }
    const chineseRegex: RegExp = /[\u4e00-\u9fa5]/
    return chineseRegex.test(input)
  }

  /**
   * Batch validate input against multiple rules
   * Each rule is evaluated independently, returning a ValidateResult per rule
   */
  static validate(input: string, rules: ValidateRule[]): ValidateResult[] {
    const results: ValidateResult[] = []
    for (let i = 0; i < rules.length; i++) {
      const rule: ValidateRule = rules[i]
      const passed: boolean = rule.validator(input)
      results.push({
        ruleName: rule.name,
        passed: passed,
        message: rule.message
      })
    }
    return results
  }
}
