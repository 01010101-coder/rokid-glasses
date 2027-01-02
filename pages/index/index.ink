<script def>
{
  "navigationBarTitleText": "Jarvis HUD"
}
</script>

<script setup>
import { loadRecipeDetail, loadRecipesList, loadTodayData } from '../../api.js';

function formatTimer(totalSeconds) {
  const mins = Math.floor(totalSeconds / 60);
  const secs = totalSeconds % 60;
  const mm = mins < 10 ? '0' + mins : '' + mins;
  const ss = secs < 10 ? '0' + secs : '' + secs;
  return mm + ':' + ss;
}

export default {
  data: {
    activeTab: 'today',
    mode: 'DEMO',
    loading: true,
    error: '',
    dateLabel: '',
    timeLocal: '',
    dailyLimit: '—',
    weeklyLimit: '—',
    balance: '—',
    cashflowWarning: false,
    limits: [],
    events: [],
    calendarConfigured: false,
    reminders: [],
    recipes: [],
    selectedRecipeIdx: 0,
    activeRecipe: null,
    recipeSection: 'steps',
    stepIndex: 0,
    timerSeconds: 180,
    timerRunning: false,
    timerLabel: '03:00'
  },

  _timerHandle: null,

  onLoad() {
    this.refreshAll();
  },

  onUnload() {
    this.stopTimerInterval();
  },

  async refreshAll() {
    this.setData({ loading: true, error: '' });
    const [todayRes, recipesRes] = await Promise.all([
      loadTodayData(),
      loadRecipesList()
    ]);
    const t = todayRes.data || {};
    const fin = t.finance || {};
    const cal = t.calendar || {};
    this.setData({
      loading: false,
      mode: todayRes.mode,
      error: todayRes.error || recipesRes.error || '',
      dateLabel: t.date_label || '',
      timeLocal: t.time_local || '',
      dailyLimit: fin.daily_limit || '—',
      weeklyLimit: fin.weekly_limit || '—',
      balance: fin.current_balance || '—',
      cashflowWarning: Boolean(fin.cashflow_warning),
      limits: fin.limits || [],
      events: cal.events || [],
      calendarConfigured: Boolean(cal.configured),
      reminders: t.reminders || [],
      recipes: recipesRes.recipes || [],
      selectedRecipeIdx: 0
    });
  },

  switchToToday() {
    this.setData({ activeTab: 'today', activeRecipe: null });
  },

  switchToRecipes() {
    this.setData({ activeTab: 'recipes' });
  },

  async openRecipeByIndex(idx) {
    const list = this.data.recipes || [];
    const item = list[idx];
    if (!item) return;
    this.setData({ loading: true, error: '' });
    const res = await loadRecipeDetail(item.id);
    if (!res.recipe) {
      this.setData({ loading: false, error: res.error || 'Не удалось открыть рецепт' });
      return;
    }
    const defaultSec = (res.recipe.cook_time_minutes || 3) * 60;
    this.stopTimerInterval();
    this.setData({
      loading: false,
      activeRecipe: res.recipe,
      recipeSection: 'steps',
      stepIndex: 0,
      timerSeconds: defaultSec,
      timerRunning: false,
      timerLabel: formatTimer(defaultSec)
    });
  },

  handleRecipeTap(event) {
    const idx = Number(event.currentTarget.dataset.index || 0);
    this.setData({ selectedRecipeIdx: idx });
    this.openRecipeByIndex(idx);
  },

  closeRecipe() {
    this.stopTimerInterval();
    this.setData({ activeRecipe: null, timerRunning: false });
  },

  setRecipeSection(event) {
    const sec = event.currentTarget.dataset.section || 'steps';
    this.setData({ recipeSection: sec });
  },

  prevStep() {
    if (this.data.stepIndex > 0) {
      this.setData({ stepIndex: this.data.stepIndex - 1 });
    }
  },

  nextStep() {
    const steps = (this.data.activeRecipe && this.data.activeRecipe.steps) || [];
    if (this.data.stepIndex + 1 < steps.length) {
      this.setData({ stepIndex: this.data.stepIndex + 1 });
    }
  },

  addMinute() {
    const next = this.data.timerSeconds + 60;
    this.setData({ timerSeconds: next, timerLabel: formatTimer(next) });
  },

  stopTimerInterval() {
    if (this._timerHandle) {
      clearInterval(this._timerHandle);
      this._timerHandle = null;
    }
  },

  toggleTimer() {
    if (this.data.timerRunning) {
      this.stopTimerInterval();
      this.setData({ timerRunning: false });
      return;
    }
    this.setData({ timerRunning: true });
    this._timerHandle = setInterval(() => {
      const next = this.data.timerSeconds - 1;
      if (next <= 0) {
        this.stopTimerInterval();
        this.setData({ timerSeconds: 0, timerRunning: false, timerLabel: 'ГОТОВО!' });
        return;
      }
      this.setData({ timerSeconds: next, timerLabel: formatTimer(next) });
    }, 1000);
  },

  onKeyUp(event) {
    const code = event.code;
    if (this.data.activeRecipe) {
      if (code === 'Backspace') {
        event.preventDefault();
        this.closeRecipe();
        return;
      }
      if (this.data.recipeSection === 'steps') {
        if (code === 'ArrowDown') {
          event.preventDefault();
          this.nextStep();
          return;
        }
        if (code === 'ArrowUp') {
          event.preventDefault();
          this.prevStep();
          return;
        }
      }
      if (code === 'Enter' || code === 'GlobalHook') {
        this.toggleTimer();
      }
      return;
    }

    if (this.data.activeTab === 'recipes') {
      const maxIdx = Math.max(0, (this.data.recipes || []).length - 1);
      if (code === 'ArrowDown') {
        event.preventDefault();
        this.setData({ selectedRecipeIdx: Math.min(maxIdx, this.data.selectedRecipeIdx + 1) });
        return;
      }
      if (code === 'ArrowUp') {
        event.preventDefault();
        this.setData({ selectedRecipeIdx: Math.max(0, this.data.selectedRecipeIdx - 1) });
        return;
      }
      if (code === 'Enter' || code === 'GlobalHook') {
        this.openRecipeByIndex(this.data.selectedRecipeIdx);
        return;
      }
      if (code === 'Backspace') {
        event.preventDefault();
        this.switchToToday();
      }
      return;
    }

    if (code === 'Enter' || code === 'GlobalHook') {
      this.switchToRecipes();
    }
  }
};
</script>

<page>
  <view class="screen">
    <view class="topbar">
      <view class="tabs">
        <button class="tab {{ activeTab === 'today' ? 'tab-active' : '' }}" bindtap="switchToToday">Сегодня</button>
        <button class="tab {{ activeTab === 'recipes' ? 'tab-active' : '' }}" bindtap="switchToRecipes">Рецепты</button>
      </view>
      <view class="meta">
        <text class="badge">{{ mode }}</text>
        <text class="clock">{{ timeLocal }}</text>
        <button class="btn-mini" bindtap="refreshAll">↻</button>
      </view>
    </view>

    <view ink:if="{{ error }}" class="banner-warn">
      <text class="warn-text">! {{ error }}</text>
    </view>

    <scroll-view ink:if="{{ activeTab === 'today' }}" class="body" scroll-y="true">
      <view class="section">
        <text class="section-title">{{ dateLabel }} • БЮДЖЕТ</text>
        <view class="kpi-row">
          <view class="kpi-box">
            <text class="kpi-label">НА СЕГОДНЯ</text>
            <text class="kpi-value">{{ dailyLimit }}</text>
          </view>
          <view class="kpi-box">
            <text class="kpi-label">НЕДЕЛЯ</text>
            <text class="kpi-value">{{ weeklyLimit }}</text>
          </view>
        </view>
        <text class="sub-line">Баланс: {{ balance }}</text>
        <view ink:for="{{ limits }}" class="row-line">
          <text class="row-text">{{ item.summary_line }}</text>
        </view>
      </view>

      <view class="section">
        <text class="section-title">КАЛЕНДАРЬ</text>
        <view ink:if="{{ events.length === 0 }}" class="row-line">
          <text class="muted">{{ calendarConfigured ? 'Событий нет' : 'Подключи iCloud CalDAV в .env' }}</text>
        </view>
        <view ink:for="{{ events }}" class="row-line">
          <text class="row-time">{{ item.is_today ? item.time : item.date_label + ' ' + item.time }}</text>
          <text class="row-text">{{ item.title }}</text>
        </view>
      </view>

      <view class="section">
        <text class="section-title">НАПОМИНАНИЯ</text>
        <view ink:if="{{ reminders.length === 0 }}" class="row-line">
          <text class="muted">Активных напоминаний нет</text>
        </view>
        <view ink:for="{{ reminders }}" class="row-line">
          <text class="row-time">{{ item.next_run_local }}</text>
          <text class="row-text">{{ item.title }}</text>
        </view>
      </view>
    </scroll-view>

    <view ink:elif="{{ activeRecipe }}" class="recipe-view">
      <view class="recipe-head">
        <button class="btn-mini" bindtap="closeRecipe">←</button>
        <text class="recipe-title">{{ activeRecipe.title }}</text>
        <button class="btn-timer {{ timerRunning ? 'tab-active' : '' }}" bindtap="toggleTimer">{{ timerLabel }}</button>
        <button class="btn-mini" bindtap="addMinute">+1м</button>
      </view>

      <view class="subtabs">
        <button class="subtab {{ recipeSection === 'steps' ? 'tab-active' : '' }}" data-section="steps" bindtap="setRecipeSection">Шаги</button>
        <button class="subtab {{ recipeSection === 'ingredients' ? 'tab-active' : '' }}" data-section="ingredients" bindtap="setRecipeSection">Продукты</button>
        <button class="subtab {{ recipeSection === 'notes' ? 'tab-active' : '' }}" data-section="notes" bindtap="setRecipeSection">Заметки</button>
      </view>

      <view ink:if="{{ recipeSection === 'steps' }}" class="step-card">
        <text class="step-counter">Шаг {{ stepIndex + 1 }} / {{ activeRecipe.steps.length }}</text>
        <text class="step-text">{{ activeRecipe.steps[stepIndex] || 'Шаги не указаны' }}</text>
        <view class="step-nav">
          <button class="btn-nav" bindtap="prevStep">← Пред</button>
          <button class="btn-nav" bindtap="nextStep">След →</button>
        </view>
      </view>

      <scroll-view ink:elif="{{ recipeSection === 'ingredients' }}" class="body-sub" scroll-y="true">
        <text class="section-title">ОБЯЗАТЕЛЬНО</text>
        <view ink:for="{{ activeRecipe.required_ingredients }}" class="row-line">
          <text class="row-text">• {{ item }}</text>
        </view>
        <text ink:if="{{ activeRecipe.optional_ingredients.length > 0 }}" class="section-title">ДОПОЛНИТЕЛЬНО</text>
        <view ink:for="{{ activeRecipe.optional_ingredients }}" class="row-line">
          <text class="muted">• {{ item }}</text>
        </view>
      </scroll-view>

      <scroll-view ink:else class="body-sub" scroll-y="true">
        <view ink:if="{{ activeRecipe.notes.length === 0 }}" class="row-line">
          <text class="muted">Заметок пока нет</text>
        </view>
        <view ink:for="{{ activeRecipe.notes }}" class="row-line">
          <text class="row-text">• {{ item }}</text>
        </view>
      </scroll-view>
    </view>

    <scroll-view ink:else class="body" scroll-y="true">
      <text class="section-title">МОИ РЕЦЕПТЫ</text>
      <view ink:if="{{ recipes.length === 0 }}" class="row-line">
        <text class="muted">Рецептов пока нет</text>
      </view>
      <view
        ink:for="{{ recipes }}"
        data-index="{{ index }}"
        bindtap="handleRecipeTap"
        class="recipe-item {{ selectedRecipeIdx === index ? 'recipe-selected' : '' }}"
      >
        <text class="recipe-item-title">{{ item.title }}</text>
        <text class="recipe-item-meta">{{ item.cook_time_minutes ? item.cook_time_minutes + ' мин' : '' }}</text>
      </view>
    </scroll-view>
  </view>
</page>

<style>
.screen {
  display: flex;
  flex-direction: column;
  height: 100vh;
  padding: 12px 16px;
  box-sizing: border-box;
  color: #40FF5E;
}

.topbar {
  display: flex;
  flex-direction: row;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 10px;
  flex-shrink: 0;
}

.tabs {
  display: flex;
  flex-direction: row;
  gap: 8px;
}

.meta {
  display: flex;
  flex-direction: row;
  align-items: center;
  gap: 8px;
}

.tab, .subtab, .btn-mini, .btn-timer, .btn-nav {
  color: #40FF5E;
  border: 1px solid #40ff5d55;
  border-radius: 8px;
  padding: 4px 10px;
  font-size: 16px;
  line-height: 20px;
  text-align: center;
  box-sizing: border-box;
}

.tab-active {
  border: 2px solid #40FF5E;
}

.badge {
  font-size: 12px;
  border: 1px solid #40ff5d66;
  border-radius: 6px;
  padding: 2px 6px;
}

.clock {
  font-size: 18px;
}

.banner-warn {
  border: 1px solid #40FF5E;
  border-radius: 8px;
  padding: 6px 10px;
  margin-bottom: 8px;
  flex-shrink: 0;
}

.warn-text {
  font-size: 15px;
}

.body {
  flex: 1;
  height: 260px;
  overflow: hidden;
}

.body-sub {
  flex: 1;
  height: 190px;
  overflow: hidden;
}

.section {
  margin-bottom: 14px;
}

.section-title {
  font-size: 14px;
  opacity: 0.75;
  margin-bottom: 6px;
}

.kpi-row {
  display: flex;
  flex-direction: row;
  gap: 10px;
  margin-bottom: 6px;
}

.kpi-box {
  flex: 1;
  border: 1px solid #40ff5d66;
  border-radius: 10px;
  padding: 8px 10px;
}

.kpi-label {
  font-size: 12px;
  opacity: 0.75;
}

.kpi-value {
  font-size: 22px;
  line-height: 26px;
}

.sub-line {
  font-size: 15px;
  opacity: 0.85;
  margin-bottom: 4px;
}

.row-line {
  display: flex;
  flex-direction: row;
  gap: 10px;
  margin-bottom: 6px;
}

.row-time {
  font-size: 17px;
  min-width: 64px;
}

.row-text {
  font-size: 17px;
  line-height: 22px;
  flex: 1;
}

.muted {
  font-size: 16px;
  opacity: 0.65;
}

.recipe-item {
  display: flex;
  flex-direction: row;
  justify-content: space-between;
  align-items: center;
  border: 1px solid #40ff5d44;
  border-radius: 10px;
  padding: 10px 12px;
  margin-bottom: 8px;
}

.recipe-selected {
  border: 2px solid #40FF5E;
}

.recipe-item-title {
  font-size: 18px;
}

.recipe-item-meta {
  font-size: 15px;
  opacity: 0.8;
}

.recipe-view {
  display: flex;
  flex-direction: column;
  flex: 1;
}

.recipe-head {
  display: flex;
  flex-direction: row;
  align-items: center;
  gap: 8px;
  margin-bottom: 8px;
  flex-shrink: 0;
}

.recipe-title {
  font-size: 19px;
  flex: 1;
}

.subtabs {
  display: flex;
  flex-direction: row;
  gap: 8px;
  margin-bottom: 10px;
  flex-shrink: 0;
}

.step-card {
  border: 1px solid #40ff5d66;
  border-radius: 12px;
  padding: 12px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.step-counter {
  font-size: 14px;
  opacity: 0.8;
}

.step-text {
  font-size: 20px;
  line-height: 26px;
}

.step-nav {
  display: flex;
  flex-direction: row;
  justify-content: space-between;
  margin-top: 6px;
}
</style>
