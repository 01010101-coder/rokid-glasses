import { CONFIG, DEMO_RECIPES, DEMO_TODAY } from './config.js';

export function isLiveMode() {
  return Boolean(CONFIG.API_BASE_URL && CONFIG.API_TOKEN);
}

async function apiGet(path) {
  const base = CONFIG.API_BASE_URL.replace(/\/+$/, '');
  const response = await fetch(`${base}${path}`, {
    method: 'GET',
    headers: {
      Authorization: `Bearer ${CONFIG.API_TOKEN}`,
      Accept: 'application/json'
    }
  });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status}`);
  }
  return await response.json();
}

export async function loadTodayData() {
  if (!isLiveMode()) {
    return { mode: 'DEMO', data: DEMO_TODAY, error: '' };
  }
  try {
    const data = await apiGet('/api/glasses/today');
    return { mode: 'LIVE', data, error: '' };
  } catch (err) {
    return {
      mode: 'OFFLINE',
      data: DEMO_TODAY,
      error: err && err.message ? err.message : 'Нет связи с сервером'
    };
  }
}

export async function loadRecipesList() {
  if (!isLiveMode()) {
    return { mode: 'DEMO', recipes: DEMO_RECIPES, error: '' };
  }
  try {
    const res = await apiGet('/api/glasses/recipes');
    return { mode: 'LIVE', recipes: res.recipes || [], error: '' };
  } catch (err) {
    return {
      mode: 'OFFLINE',
      recipes: DEMO_RECIPES,
      error: err && err.message ? err.message : 'Нет связи с сервером'
    };
  }
}

export async function loadRecipeDetail(recipeId) {
  if (!isLiveMode()) {
    const found = DEMO_RECIPES.find((r) => r.id === recipeId) || DEMO_RECIPES[0];
    return { recipe: found, error: '' };
  }
  try {
    const recipe = await apiGet(`/api/glasses/recipes/${recipeId}`);
    return { recipe, error: '' };
  } catch (err) {
    return {
      recipe: null,
      error: err && err.message ? err.message : 'Ошибка загрузки рецепта'
    };
  }
}
