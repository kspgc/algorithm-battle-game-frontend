export interface BoardUnit {
  id: string
  owner: string
  unitType: string
  x: number
  y: number
  hp: number
  maxHp: number
  alive: boolean
}

export interface ParsedReplayGame {
  format: 'proposed' | 'legacy' | 'empty' | 'unknown'
  states: BoardUnit[][]
  actionLogs: string[][]
}

interface Point {
  x: number
  y: number
}

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value)

const asNumber = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback

const asString = (value: unknown, fallback = ''): string =>
  typeof value === 'string' ? value : fallback

const readPoint = (value: unknown): Point | null => {
  if (!isRecord(value)) return null
  const x = value.x
  const y = value.y
  if (typeof x !== 'number' || typeof y !== 'number') return null
  return { x, y }
}

const cloneUnits = (units: BoardUnit[]): BoardUnit[] => units.map((unit) => ({ ...unit }))

const DIRECTIONS: Record<string, Point> = {
  right: { x: 1, y: 0 },
  left: { x: -1, y: 0 },
  up: { x: 0, y: 1 },
  down: { x: 0, y: -1 },
}

const parseUnits = (rawUnits: unknown): BoardUnit[] => {
  if (!Array.isArray(rawUnits)) return []
  const units: BoardUnit[] = []
  for (const raw of rawUnits) {
    if (!isRecord(raw)) continue
    const id = asString(raw.id)
    if (!id) continue
    const pos = readPoint(raw.pos) ?? { x: 0, y: 0 }
    const maxHp = asNumber(raw.max_hp, asNumber(raw.hp, 1))
    units.push({
      id,
      owner: asString(raw.owner, 'player_one'),
      unitType: asString(raw.type, 'UNIT'),
      x: pos.x,
      y: pos.y,
      hp: asNumber(raw.hp, maxHp),
      maxHp,
      alive: raw.alive === false ? false : asNumber(raw.hp, maxHp) > 0,
    })
  }
  return units
}

const findUnit = (units: BoardUnit[], id: string) => units.find((unit) => unit.id === id)

const applyAction = (units: BoardUnit[], rawAction: unknown, logs: string[]) => {
  if (!isRecord(rawAction)) return
  const actionType = asString(rawAction.type, asString(rawAction.action, '')).toLowerCase()
  const unitId = asString(rawAction.unit)
  if (actionType === 'move') {
    const unit = findUnit(units, unitId)
    if (!unit) return
    const from = readPoint(rawAction.from) ?? { x: unit.x, y: unit.y }
    const to = readPoint(rawAction.to)
    const direction = asString(rawAction.direct)
    if (to) {
      unit.x = to.x
      unit.y = to.y
    } else if (direction && DIRECTIONS[direction]) {
      unit.x = from.x + DIRECTIONS[direction].x
      unit.y = from.y + DIRECTIONS[direction].y
    } else {
      return
    }
    logs.push(`MOVE ${unit.id} -> (${unit.x}, ${unit.y})`)
    return
  }

  if (actionType === 'attack' || actionType === 'skill') {
    const targetId = asString(rawAction.target)
    const target = findUnit(units, targetId)
    const damage = asNumber(rawAction.damage, 1)
    if (!target) {
      logs.push(`${actionType.toUpperCase()} ${unitId} -> ${targetId}`)
      return
    }
    target.hp = Math.max(0, target.hp - damage)
    if (target.hp === 0) target.alive = false
    logs.push(`${actionType.toUpperCase()} ${unitId} -> ${targetId} (-${damage})`)
    return
  }

  if (actionType === 'hurt') {
    const target = findUnit(units, unitId || asString(rawAction.target))
    if (!target) return
    const damage = asNumber(rawAction.damage, 1)
    target.hp = Math.max(0, target.hp - damage)
    if (target.hp === 0) target.alive = false
    logs.push(`HURT ${target.id} (-${damage})`)
    return
  }

  if (actionType === 'death' || actionType === 'die') {
    const unit = findUnit(units, unitId || asString(rawAction.target))
    if (!unit) return
    unit.hp = 0
    unit.alive = false
    logs.push(`DEATH ${unit.id}`)
    return
  }

  if (actionType === 'idle') {
    if (unitId) logs.push(`IDLE ${unitId}`)
    return
  }

  console.debug('[replay] ignored unknown action', rawAction)
}

const parseLegacy = (frame: Record<string, unknown>): ParsedReplayGame => {
  const init = frame.init
  const units: BoardUnit[] = []
  if (isRecord(init) && isRecord(init.unit)) {
    const teamMap: [string, string][] = [
      ['b', 'player_one'],
      ['r', 'player_two'],
    ]
    for (const [teamKey, owner] of teamMap) {
      const list = init.unit[teamKey]
      if (!Array.isArray(list)) continue
      const counts: Record<string, number> = {}
      for (const item of list) {
        const unitType = asString(item, 'UNIT')
        const index = counts[unitType] ?? 0
        counts[unitType] = index + 1
        const baseId = index === 0 ? `${unitType}${teamKey}` : `${unitType}${index}${teamKey}`
        const rowIndex = units.filter((u) => u.owner === owner).length
        units.push({
          id: baseId,
          owner,
          unitType,
          x: owner === 'player_one' ? 0 : 7,
          y: rowIndex,
          hp: 3,
          maxHp: 3,
          alive: true,
        })
      }
    }
  }

  const states: BoardUnit[][] = [cloneUnits(units)]
  const actionLogs: string[][] = []

  if (Array.isArray(frame.log)) {
    for (const rawTurn of frame.log) {
      if (!Array.isArray(rawTurn)) continue
      const current = cloneUnits(states[states.length - 1] ?? [])
      const logs: string[] = []
      for (const action of rawTurn) {
        applyAction(current, action, logs)
      }
      states.push(current)
      actionLogs.push(logs)
    }
  }

  return { format: 'legacy', states, actionLogs }
}

export function parseReplayFrames(frames: unknown[]): ParsedReplayGame {
  if (!Array.isArray(frames) || frames.length === 0) {
    return { format: 'empty', states: [], actionLogs: [] }
  }

  const first = frames[0]
  if (!isRecord(first)) {
    return { format: 'unknown', states: [], actionLogs: [] }
  }

  if (first.type === 'init' || Array.isArray(first.units)) {
    const initialUnits = parseUnits(first.units)
    const states: BoardUnit[][] = [cloneUnits(initialUnits)]
    const actionLogs: string[][] = []

    for (const frame of frames.slice(1)) {
      if (!isRecord(frame)) continue
      const current = cloneUnits(states[states.length - 1] ?? [])
      const logs: string[] = []
      if (Array.isArray(frame.actions)) {
        for (const action of frame.actions) {
          applyAction(current, action, logs)
        }
      }
      states.push(current)
      actionLogs.push(logs)
    }

    return { format: 'proposed', states, actionLogs }
  }

  if ('init' in first || Array.isArray(first.log)) {
    return parseLegacy(first)
  }

  return { format: 'unknown', states: [], actionLogs: [] }
}
