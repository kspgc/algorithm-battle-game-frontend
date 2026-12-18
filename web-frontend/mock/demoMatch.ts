const playerOne = {
  bot_id: 101,
  bot_name: 'Alpha',
  user_id: 1,
  user_name: 'alice',
  language: 'python',
}

const playerTwo = {
  bot_id: 102,
  bot_name: 'Beta',
  user_id: 2,
  user_name: 'bob',
  language: 'cpp',
}

const game1Frames = [
  {
    type: 'init',
    first_mover: 'player_one',
    units: [
      { id: '盜賊b', owner: 'player_one', type: '盜賊', pos: { x: 0, y: 0 }, hp: 2, max_hp: 2 },
      { id: '雙子0b', owner: 'player_one', type: '雙子', pos: { x: 0, y: 1 }, hp: 3, max_hp: 3 },
      { id: '坦克b', owner: 'player_one', type: '坦克', pos: { x: 0, y: 2 }, hp: 5, max_hp: 5 },
      { id: '雙子r', owner: 'player_two', type: '雙子', pos: { x: 5, y: 1 }, hp: 3, max_hp: 3 },
      { id: '槍兵r', owner: 'player_two', type: '槍兵', pos: { x: 5, y: 2 }, hp: 3, max_hp: 3 },
      { id: '坦克r', owner: 'player_two', type: '坦克', pos: { x: 5, y: 3 }, hp: 5, max_hp: 5 },
    ],
  },
  {
    type: 'turn',
    turn: 1,
    actions: [
      { type: 'move', unit: '坦克b', from: { x: 0, y: 2 }, to: { x: 1, y: 2 } },
      { type: 'move', unit: '雙子0b', from: { x: 0, y: 1 }, to: { x: 1, y: 1 } },
      { type: 'move', unit: '槍兵r', from: { x: 5, y: 2 }, to: { x: 4, y: 2 } },
    ],
  },
  {
    type: 'turn',
    turn: 2,
    actions: [
      { type: 'move', unit: '坦克b', from: { x: 1, y: 2 }, to: { x: 2, y: 2 } },
      { type: 'attack', unit: '槍兵r', target: '坦克b', damage: 1 },
    ],
  },
  {
    type: 'turn',
    turn: 3,
    actions: [
      { type: 'attack', unit: '坦克b', target: '槍兵r', damage: 2 },
      { type: 'move', unit: '雙子0b', from: { x: 1, y: 1 }, to: { x: 2, y: 1 } },
    ],
  },
  {
    type: 'turn',
    turn: 4,
    actions: [
      { type: 'attack', unit: '雙子0b', target: '槍兵r', damage: 1 },
      { type: 'death', unit: '槍兵r' },
      { type: 'move', unit: '坦克r', from: { x: 5, y: 3 }, to: { x: 4, y: 3 } },
    ],
  },
  {
    type: 'turn',
    turn: 5,
    actions: [
      { type: 'attack', unit: '坦克b', target: '坦克r', damage: 3 },
      { type: 'attack', unit: '坦克r', target: '坦克b', damage: 1 },
    ],
  },
]

const game2Frames = [
  {
    type: 'init',
    first_mover: 'player_two',
    units: [
      { id: '盜賊b', owner: 'player_one', type: '盜賊', pos: { x: 0, y: 0 }, hp: 2, max_hp: 2 },
      { id: '雙子0b', owner: 'player_one', type: '雙子', pos: { x: 0, y: 1 }, hp: 3, max_hp: 3 },
      { id: '坦克b', owner: 'player_one', type: '坦克', pos: { x: 0, y: 2 }, hp: 5, max_hp: 5 },
      { id: '雙子r', owner: 'player_two', type: '雙子', pos: { x: 5, y: 1 }, hp: 3, max_hp: 3 },
      { id: '槍兵r', owner: 'player_two', type: '槍兵', pos: { x: 5, y: 2 }, hp: 3, max_hp: 3 },
      { id: '坦克r', owner: 'player_two', type: '坦克', pos: { x: 5, y: 3 }, hp: 5, max_hp: 5 },
    ],
  },
  {
    type: 'turn',
    turn: 1,
    actions: [
      { type: 'move', unit: '雙子r', from: { x: 5, y: 1 }, to: { x: 4, y: 1 } },
      { type: 'move', unit: '坦克b', from: { x: 0, y: 2 }, to: { x: 1, y: 2 } },
    ],
  },
  {
    type: 'turn',
    turn: 2,
    actions: [
      { type: 'attack', unit: '雙子r', target: '雙子0b', damage: 1 },
      { type: 'move', unit: '盜賊b', from: { x: 0, y: 0 }, to: { x: 1, y: 0 } },
    ],
  },
  {
    type: 'turn',
    turn: 3,
    actions: [
      { type: 'attack', unit: '雙子0b', target: '雙子r', damage: 2 },
      { type: 'attack', unit: '坦克r', target: '雙子0b', damage: 2 },
      { type: 'death', unit: '雙子0b' },
    ],
  },
]

export const demoMatch = {
  id: 'mock-demo',
  game_type: 'tactics',
  status: 'finished',
  player_one: playerOne,
  player_two: playerTwo,
  winner: 'player_one',
  player_one_total_score: 2,
  player_two_total_score: 0,
  created_at: '2026-12-15T10:00:00Z',
  started_at: '2026-12-15T10:00:01Z',
  finished_at: '2026-12-15T10:00:05Z',
  seed: 812736451,
  error_message: null,
  games: [
    {
      game_number: 1,
      first_mover: 'player_one',
      winner: 'player_one',
      player_one_score: 1,
      player_two_score: 0,
      termination_reason: 'max_steps_exceeded',
      has_replay: true,
      player_one_stderr: '',
      player_two_stderr: '',
    },
    {
      game_number: 2,
      first_mover: 'player_two',
      winner: 'player_one',
      player_one_score: 1,
      player_two_score: 0,
      termination_reason: 'max_steps_exceeded',
      has_replay: true,
      player_one_stderr: '',
      player_two_stderr: '',
    },
  ],
}

export const demoReplay = {
  match_id: 'mock-demo',
  game_type: 'tactics',
  seed: 812736451,
  winner: 'player_one',
  player_one_total_score: 2,
  player_two_total_score: 0,
  player_one: playerOne,
  player_two: playerTwo,
  games: [
    {
      game_number: 1,
      first_mover: 'player_one',
      winner: 'player_one',
      player_one_score: 1,
      player_two_score: 0,
      termination_reason: 'max_steps_exceeded',
      player_one_stderr: '',
      player_two_stderr: '',
      replay_frames: game1Frames,
    },
    {
      game_number: 2,
      first_mover: 'player_two',
      winner: 'player_one',
      player_one_score: 1,
      player_two_score: 0,
      termination_reason: 'max_steps_exceeded',
      player_one_stderr: '',
      player_two_stderr: '',
      replay_frames: game2Frames,
    },
  ],
}
