import type { Language } from './api'

export interface LanguageOption {
  value: Language
  label: string
  available: boolean
  note?: string
}

// 尚未支援的語言以 available: false 標記；之後啟用只需改這裡。
export const LANGUAGE_OPTIONS: LanguageOption[] = [
  { value: 'python', label: 'PYTHON', available: true },
  { value: 'cpp', label: 'C++', available: true },
  { value: 'javascript', label: 'JAVASCRIPT', available: true },
  { value: 'rust', label: 'RUST', available: true },
  { value: 'typescript', label: 'TYPESCRIPT', available: false, note: 'COMING SOON' },
]

export function formatLanguage(language: Language): string {
  return LANGUAGE_OPTIONS.find((option) => option.value === language)?.label ?? language.toUpperCase()
}

export function isLanguageAvailable(language: Language): boolean {
  return LANGUAGE_OPTIONS.find((option) => option.value === language)?.available ?? false
}
