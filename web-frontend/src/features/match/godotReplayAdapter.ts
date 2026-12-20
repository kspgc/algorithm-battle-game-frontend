import type { FirstMover, ReplayGame } from './api'

// 暫時性的 legacy Godot 命名轉換層。
// 之後若 Godot 端與引擎統一單位命名與 replay 格式，可移除這個檔案。
type GodotSide = 'b' | 'r'

export interface GodotReplayAction {
  unit: string
  action: string
  direct: string | null
}

export interface GodotReplayData {
  init: {
    first: GodotSide
    unit: Record<GodotSide, string[]>
  }
  log: GodotReplayAction[][]
}

const UNIT_TYPE_BY_CODE: Record<string, string> = {
  th: '盜賊',
  tw: '雙子',
  la: '槍兵',
  ta: '坦克',
}

const LOG_UNIT_NAME_BY_CODE: Record<string, string> = {
  th: '盜賊',
  tw0: '雙子0',
  tw1: '雙子1',
  la: '槍兵',
  ta: '坦克',
}

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value)

const readUnitTypes = (value: unknown): string[] | null => {
  if (!Array.isArray(value)) return null
  if (!value.every((item): item is string => typeof item === 'string')) return null
  return value
}

const findReplayFrame = (frames: unknown[]): Record<string, unknown> | null => {
  const candidate = frames.find(
    (frame) => isRecord(frame) && 'init' in frame && 'log' in frame,
  )
  return isRecord(candidate) ? candidate : null
}

const normalizeUnitType = (unitType: string): string =>
  UNIT_TYPE_BY_CODE[unitType] ?? unitType

const normalizeLogUnitName = (unitName: string): string => {
  const match = /^(.+)_([br])$/.exec(unitName)
  if (!match) return unitName

  const baseName = match[1]
  const side = match[2]
  if (!baseName || !side) return unitName

  const mappedBaseName = LOG_UNIT_NAME_BY_CODE[baseName] ?? baseName
  return `${mappedBaseName}${side}`
}

const normalizeLog = (rawLog: unknown[]): GodotReplayAction[][] | null => {
  const normalizedLog: GodotReplayAction[][] = []

  for (const rawTick of rawLog) {
    if (!Array.isArray(rawTick)) return null

    const normalizedTick: GodotReplayAction[] = []
    for (const rawAction of rawTick) {
      if (!isRecord(rawAction)) return null
      if (typeof rawAction.unit !== 'string' || typeof rawAction.action !== 'string') {
        return null
      }

      normalizedTick.push({
        unit: normalizeLogUnitName(rawAction.unit),
        action: rawAction.action,
        direct: typeof rawAction.direct === 'string' ? rawAction.direct : null,
      })
    }
    normalizedLog.push(normalizedTick)
  }

  return normalizedLog
}

const resolveFirstSide = (firstMover: FirstMover): GodotSide =>
  firstMover === 'player_one' ? 'b' : 'r'

export const normalizeGodotReplayData = (game: ReplayGame): GodotReplayData | null => {
  if (!Array.isArray(game.replay_frames)) return null

  const frame = findReplayFrame(game.replay_frames)
  if (!frame || !isRecord(frame.init) || !Array.isArray(frame.log)) return null
  if (!isRecord(frame.init.unit)) return null

  const blueUnits = readUnitTypes(frame.init.unit.b)
  const redUnits = readUnitTypes(frame.init.unit.r)
  if (!blueUnits || !redUnits) return null

  const normalizedLog = normalizeLog(frame.log)
  if (!normalizedLog) return null

  return {
    init: {
      first: resolveFirstSide(game.first_mover),
      unit: {
        b: blueUnits.map(normalizeUnitType),
        r: redUnits.map(normalizeUnitType),
      },
    },
    log: normalizedLog,
  }
}
