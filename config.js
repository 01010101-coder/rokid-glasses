// Настройка подключения к твоему серверу tg-managet-bot.
// Пока API_BASE_URL пустой — очки работают в DEMO-режиме, чтобы сразу проверить интерфейс.
// Как только поднимешь HTTPS для tg-managet-bot (GLASSES_API_ENABLED=true),
// впиши сюда свой URL (без слеша в конце) и токен из .env (GLASSES_API_TOKEN).

export const CONFIG = {
  API_BASE_URL: '',
  API_TOKEN: ''
};

export const DEMO_TODAY = {
  date_label: 'Сб, 2 янв',
  time_local: '13:50',
  timezone: 'Europe/Minsk',
  calendar: {
    configured: true,
    events: [
      { time: '15:00', title: 'Созвон по проекту', date_label: 'Сегодня', is_today: true },
      { time: '18:30', title: 'Тренировка', date_label: 'Сегодня', is_today: true },
      { time: '11:00', title: 'Кофе с друзьями', date_label: 'Завтра', is_today: false }
    ],
    error: null
  },
  finance: {
    initialized: true,
    daily_limit: '48.50 BYN',
    weekly_limit: '310.00 BYN',
    current_balance: '1 420.00 BYN',
    days_remaining: 10,
    cashflow_warning: false,
    limits: [
      { title: 'Кафе', status: 'approaching', summary_line: 'Кафе (неделя): 42 / 50 BYN' }
    ]
  },
  reminders: [
    { id: 'demo1', title: 'Выпить витамины', next_run_local: '20:00' },
    { id: 'demo2', title: 'Оплатить подписку', next_run_local: '05.01 10:00' }
  ]
};

export const DEMO_RECIPES = [
  {
    id: 1,
    title: 'Сырники на завтрак',
    cook_time_minutes: 15,
    tags: ['завтрак', 'быстро'],
    required_ingredients: [
      'Творог (400 г)',
      'Яйцо (1 шт)',
      'Мука (3 ст.л.)',
      'Сметана / Греческий йогурт (2 ст.л.)'
    ],
    optional_ingredients: ['Ванилин', 'Сахар (1 ст.л.)'],
    steps: [
      'Размять творог вилкой с яйцом и сахаром до однородности.',
      'Добавить муку и сформировать 6–8 небольших шайб.',
      'Обжаривать на среднем огне по 3 минуты с каждой стороны под крышкой.'
    ],
    notes: ['Творог лучше брать 9%, не влажный.']
  },
  {
    id: 2,
    title: 'Паста с курицей в сливках',
    cook_time_minutes: 25,
    tags: ['ужин'],
    required_ingredients: [
      'Куриная грудка / Индейка (300 г)',
      'Паста (200 г)',
      'Сливки 20% (200 мл)'
    ],
    optional_ingredients: ['Чеснок (2 зубчика)', 'Пармезан'],
    steps: [
      'Поставить вариться пасту до состояния аль денте.',
      'Обжарить нарезанную курицу 6 минут до золотистой корочки.',
      'Влить сливки с чесноком, тушить 4 минуты и смешать с пастой.'
    ],
    notes: ['Добавить половник воды от пасты для нежного соуса.']
  }
];
