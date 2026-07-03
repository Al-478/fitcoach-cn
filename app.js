const app = document.querySelector("#app");
const styleButtons = Array.from(document.querySelectorAll(".style-button"));

let activeTheme = "a";
let activePage = "today";

const pages = [
  { id: "today", label: "今日", icon: "今" },
  { id: "plan", label: "计划", icon: "周" },
  { id: "player", label: "执行", icon: "练" },
  { id: "data", label: "数据", icon: "数" },
  { id: "profile", label: "我的", icon: "我" }
];

function shell(content) {
  return `
    <section class="page">${content}</section>
    <nav class="bottom-nav" aria-label="底部页面导航">
      ${pages
        .map(
          (page) => `
            <button class="nav-button ${activePage === page.id ? "is-active" : ""}" type="button" data-page="${page.id}">
              <span>${page.icon}</span>
              ${page.label}
            </button>
          `
        )
        .join("")}
    </nav>
  `;
}

function header(eyebrow, title, action = "调") {
  return `
    <header class="screen-header">
      <div>
        <p class="eyebrow">${eyebrow}</p>
        <h2>${title}</h2>
      </div>
      <button class="header-action" type="button" aria-label="${action}">${action}</button>
    </header>
  `;
}

function metric(label, value, hint) {
  return `
    <article class="metric-tile">
      <div class="metric-label">${label}</div>
      <div class="metric-value">${value}</div>
      <div class="metric-hint">${hint}</div>
    </article>
  `;
}

function exercise(index, title, meta, tag) {
  return `
    <article class="exercise-row">
      <div class="round-index">${index}</div>
      <div>
        <strong>${title}</strong>
        <div class="row-subtitle">${meta}</div>
      </div>
      <span class="tag">${tag}</span>
    </article>
  `;
}

function renderToday() {
  return shell(`
    ${header("早上好，今天适合稳一点", "今日训练", "日")}
    <article class="card today-card">
      <div class="card-topline">
        <span class="pill">胸 肩 手臂</span>
        <span class="status-pill">预计 32 分钟</span>
      </div>
      <h3 class="workout-title">上肢力量入门</h3>
      <div class="workout-meta">
        <span class="tag">6 个动作</span>
        <span class="tag">中低强度</span>
        <span class="tag">哑铃优先</span>
      </div>
      <button class="primary-button" type="button" data-page="player">开始训练</button>
      <div class="mini-actions">
        <button class="secondary-button" type="button">一键缩短</button>
        <button class="secondary-button" type="button">调整器械</button>
      </div>
    </article>

    <h3 class="section-title">今日活动</h3>
    <section class="metrics-grid" aria-label="健康摘要">
      ${metric("步数", "6,482", "离目标还差 1,500 步")}
      ${metric("能量", "318", "千卡，节奏正常")}
      ${metric("心率", "72", "次/分，适合训练")}
    </section>

    <h3 class="section-title">教练建议</h3>
    <p class="coach-note">肩部先热开，推举动作保留两次余力。</p>

    <h3 class="section-title">动作预览</h3>
    <section class="exercise-list">
      ${exercise("1", "肩部环绕热身", "2 组 · 每组 40 秒", "热身")}
      ${exercise("2", "跪姿俯卧撑", "3 组 · 10 次", "胸")}
      ${exercise("3", "哑铃推举", "3 组 · 8 次", "肩")}
      ${exercise("4", "弹力带划船", "3 组 · 12 次", "背")}
    </section>
  `);
}

function renderPlan() {
  const days = [
    ["一", "06", "上肢力量入门", "胸、肩、手臂 · 32 分钟", "已完成"],
    ["二", "07", "恢复拉伸", "髋、背部 · 15 分钟", "休息"],
    ["三", "08", "下肢稳定", "臀腿、核心 · 28 分钟", "未开始"],
    ["四", "09", "轻活动", "步行、拉伸 · 20 分钟", "可选"],
    ["五", "10", "全身循环", "全身 · 30 分钟", "未开始"]
  ];

  return shell(`
    ${header("7 天计划 · 家庭与哑铃", "本周计划", "换")}
    <section class="date-strip" aria-label="周视图日期条">
      ${["03", "04", "05", "06", "07", "08", "09"]
        .map((day, index) => `<button class="date-chip ${index === 3 ? "is-selected" : ""}" type="button">周${["五", "六", "日", "一", "二", "三", "四"][index]}<span>${day}</span></button>`)
        .join("")}
    </section>

    <article class="card">
      <div class="row-between">
        <div>
          <strong>目标与频率</strong>
          <div class="row-subtitle">塑形 · 每周 3 次 · 每次 30 分钟</div>
        </div>
        <span class="pill">可调整</span>
      </div>
    </article>

    <section class="week-list">
      ${days
        .map(
          ([week, date, title, meta, status]) => `
            <article class="day-card">
              <div class="day-date">${date}</div>
              <div>
                <strong>周${week} · ${title}</strong>
                <div class="row-subtitle">${meta}</div>
              </div>
              <span class="status-pill">${status}</span>
            </article>
          `
        )
        .join("")}
    </section>

    <div class="plan-controls">
      <button class="secondary-button" type="button">调整时长</button>
      <button class="secondary-button" type="button">替换场景</button>
    </div>
    <button class="primary-button" type="button" style="margin-top:10px">重新生成计划</button>
  `);
}

function renderPlayer() {
  return shell(`
    <section class="player-page">
      <div class="progress-line">
        <span class="pill">第 2 / 6 个动作</span>
        <span class="status-pill">剩余约 24 分钟</span>
      </div>
      <div class="progress-track" aria-label="训练进度"><div class="progress-fill"></div></div>

      <article class="player-panel">
        <p class="eyebrow">目标肌群：肩部、核心</p>
        <h2 class="exercise-title">哑铃推举</h2>
        <div class="workout-meta">
          <span class="tag">坐姿更稳定</span>
          <span class="tag">保留 2 次余力</span>
        </div>
        <button class="secondary-button" type="button">查看动作说明</button>

        <div class="set-table" aria-label="组记录表">
          ${[1, 2, 3]
            .map(
              (set, index) => `
                <div class="set-row">
                  <span class="set-label">第 ${set} 组</span>
                  <input class="set-input" type="text" inputmode="decimal" value="${index === 0 ? "6" : "5"} kg" aria-label="重量" />
                  <input class="set-input" type="text" inputmode="numeric" value="${index === 2 ? "8" : "10"} 次" aria-label="次数" />
                  <button class="done-button" type="button" aria-label="完成第 ${set} 组">✓</button>
                </div>
              `
            )
            .join("")}
        </div>
      </article>

      <article class="player-panel timer-card">
        <p class="eyebrow">组间休息</p>
        <div class="timer-value">01:15</div>
        <div class="mini-actions">
          <button class="secondary-button" type="button">暂停</button>
          <button class="secondary-button" type="button">跳过休息</button>
        </div>
      </article>

      <div class="player-actions">
        <button class="secondary-button" type="button">上一个</button>
        <button class="ghost-button" type="button">跳过</button>
        <button class="primary-button" type="button">下一个</button>
      </div>
    </section>
  `);
}

function renderData() {
  return shell(`
    ${header("这周已经完成 2 次训练", "训练数据", "筛")}
    <section class="metrics-grid">
      ${metric("本周训练", "2", "比上周多 1 次")}
      ${metric("总容量", "4.8k", "公斤，稳步上升")}
      ${metric("平均疲劳", "6.5", "强度合适")}
    </section>

    <h3 class="section-title">训练次数趋势</h3>
    <article class="chart-panel">
      <div class="chart-head">
        <strong>最近 6 周</strong>
        <span class="status-pill">目标每周 3 次</span>
      </div>
      <div class="bar-chart" aria-label="训练次数柱状图">
        ${[46, 70, 38, 84, 62, 78].map((height, index) => `<div class="bar" style="height:${height}%"><span>${index + 1}周</span></div>`).join("")}
      </div>
      <p class="chart-note">最近两周训练更稳定，可以继续保持当前频率。</p>
    </article>

    <article class="chart-panel">
      <div class="chart-head">
        <strong>容量趋势</strong>
        <span class="status-pill">上肢 +12%</span>
      </div>
      <div class="line-chart" aria-label="容量趋势图">
        ${[35, 54, 46, 74, 66].map((height) => `<div class="line-dot" style="margin-bottom:${height}px"></div>`).join("")}
      </div>
      <p class="chart-note">推举和划船都有进步，下次可小幅增加重量。</p>
    </article>

    <article class="chart-panel">
      <div class="chart-head">
        <strong>身体与活动</strong>
        <span class="status-pill">HealthKit 已连接</span>
      </div>
      <div class="row-between">
        <div>
          <div class="metric-value">67.8 kg</div>
          <div class="row-subtitle">体重 14 天内波动正常</div>
        </div>
        <div>
          <div class="metric-value">7,120</div>
          <div class="row-subtitle">日均步数</div>
        </div>
      </div>
    </article>
  `);
}

function renderProfile() {
  return shell(`
    ${header("个人资料与权限", "我的", "设")}
    <article class="profile-head">
      <div class="avatar">林</div>
      <div>
        <h3>林同学</h3>
        <p>初级 · 塑形 · 每周 3 次</p>
      </div>
    </article>

    <article class="subscription-band">
      <div class="row-between">
        <div>
          <h3>FitCoach Pro</h3>
          <p>解锁 AI 周计划、自动调整训练量和深度复盘。</p>
        </div>
        <span class="pill">试用中</span>
      </div>
    </article>

    <section class="settings-list">
      ${[
        ["HealthKit 权限", "步数、活动能量、心率和训练写入", "已连接"],
        ["训练提醒", "周一、周三、周五 19:30", "开启"],
        ["计划设置", "目标、频率、器械与伤病禁忌", "调整"],
        ["隐私政策", "了解健康数据的使用与删除方式", "查看"],
        ["用户协议", "订阅、自动续订和服务说明", "查看"],
        ["删除本地数据", "清除评估、计划和训练记录", "操作"]
      ]
        .map(
          ([title, subtitle, status]) => `
            <article class="settings-row">
              <div>
                <strong>${title}</strong>
                <div class="row-subtitle">${subtitle}</div>
              </div>
              <span class="chevron">${status}</span>
            </article>
          `
        )
        .join("")}
    </section>
  `);
}

function render() {
  const renderers = {
    today: renderToday,
    plan: renderPlan,
    player: renderPlayer,
    data: renderData,
    profile: renderProfile
  };

  document.body.className = `theme-${activeTheme}`;
  app.innerHTML = renderers[activePage]();

  app.querySelectorAll("[data-page]").forEach((button) => {
    button.addEventListener("click", () => {
      activePage = button.dataset.page;
      render();
    });
  });
}

styleButtons.forEach((button) => {
  button.addEventListener("click", () => {
    activeTheme = button.dataset.theme;
    styleButtons.forEach((item) => item.classList.toggle("is-active", item === button));
    render();
  });
});

render();
