<script def>
{
  "navigationBarTitleText": "Hello HUD"
}
</script>

<script setup>
export default {
  data: {
    focused: false,
    taps: 0,
    status: 'Связка работает!'
  },
  handleTap() {
    const next = this.data.taps + 1;
    this.setData({
      taps: next,
      status: 'Нажатий: ' + next
    });
  },
  onKeyUp(event) {
    if (!this.data.focused && (event.code === 'Enter' || event.code === 'GlobalHook')) {
      this.setData({
        focused: true
      });
      return;
    }
    if (this.data.focused && event.code === 'Enter') {
      this.handleTap();
      this.setData({
        focused: false
      });
    }
  }
}
</script>

<page>
  <view class="container">
    <text class="title">Hello Rokid</text>
    <text class="subtitle">{{ status }}</text>
    <button class="{{ focused ? 'focused' : '' }}" bindtap="handleTap">Нажать ({{ taps }})</button>
  </view>
</page>

<style>
.container {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 100vh;
}

.title {
  color: #40FF5E;
  width: 100%;
  text-align: center;
  font-size: 28px;
  line-height: 32px;
  margin-bottom: 12px;
}

.subtitle {
  color: #40FF5E;
  width: 100%;
  text-align: center;
  font-size: 20px;
  line-height: 24px;
  margin-bottom: 24px;
}

button {
  color: #40FF5E;
  border: 1px solid #40ff5d66;
  border-radius: 12px;
  box-sizing: border-box;
  padding: 8px 16px;
  width: 160px;
  line-height: 24px;
  text-align: center;
}

button.focused {
  border: 2px solid #40FF5E;
}
</style>
