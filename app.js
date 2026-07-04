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

const themes = {
  a: {
    name: "清爽专业",
    tone: "可靠、克制、行动优先",
    greeting: "早上好，今天适合稳一点",
    todayTitle: "上肢力量入门",
    focus: "胸 肩 手臂",
    intensity: "中低强度",
    equipment: "哑铃优先",
    coach: "肩部先热开，推举动作保留两次余力。",
    planLine: "7 天计划 · 家庭与哑铃",
    profileLine: "初级 · 塑形 · 每周 3 次",
    accentMetric: ["步数", "6,482", "离目标还差 1,500 步"]
  },
  b: {
    name: "活力运动",
    tone: "更外放、更有训练动能",
    greeting: "状态在线，今天把节奏跑起来",
    todayTitle: "上肢燃力循环",
    focus: "推 拉 核心",
    intensity: "运动感强",
    equipment: "哑铃+弹力带",
    coach: "前两组找节奏，最后一组再把速度提一点。",
    planLine: "7 天计划 · 高能家庭训练",
    profileLine: "初级 · 塑形冲刺 · 每周 3 次",
    accentMetric: ["燃力值", "82", "今天适合训练"]
  },
  c: {
    name: "极简数据",
    tone: "少装饰、高信息密度",
    greeting: "训练窗口已打开",
    todayTitle: "上肢负荷 32min",
    focus: "PUSH PULL",
    intensity: "RPE 6.5",
    equipment: "DB / BAND",
    coach: "计划负荷可执行，肩部动作不超过 RPE 7。",
    planLine: "微周期 01 · 负荷递进",
    profileLine: "Level 2 · 训练频率 3/w",
    accentMetric: ["负荷", "4.8k", "周容量 +12%"]
  },
  d: {
    name: "AI 私教工作台",
    tone: "像教练在旁边做判断",
    greeting: "AI 已根据状态微调今日安排",
    todayTitle: "私教建议：上肢稳定日",
    focus: "稳定 推举 保护肩",
    intensity: "AI 已降载",
    equipment: "可替换器械",
    coach: "昨晚恢复一般，今天不追重量，优先控制动作轨迹。",
    planLine: "AI 周计划 · 自动解释每次安排",
    profileLine: "AI 私教模式 · 每周 3 次",
    accentMetric: ["恢复分", "74", "建议保守加量"]
  },
  e: {
    name: "黑金力量",
    tone: "硬核、沉稳、适合力量训练",
    greeting: "今天进入力量训练窗口",
    todayTitle: "推举力量日",
    focus: "胸 肩 背",
    intensity: "力量优先",
    equipment: "哑铃 / 杠铃",
    coach: "每组动作做干净，重量只在最后一组试探上调。",
    planLine: "力量周期 · 推拉腿结构",
    profileLine: "力量训练 · 中级准备 · 每周 4 次",
    accentMetric: ["吨位", "4.8t", "本周目标 6.2t"]
  },
  f: {
    name: "温和生活",
    tone: "轻、亲和、低压力",
    greeting: "今天不用很猛，完成就很好",
    todayTitle: "轻力量与体态",
    focus: "肩颈 背部 核心",
    intensity: "舒适强度",
    equipment: "瑜伽垫+弹力带",
    coach: "如果肩颈紧，先多做一轮热身，再进入主训练。",
    planLine: "生活型计划 · 稳定养成",
    profileLine: "新手友好 · 塑形 · 每周 3 次",
    accentMetric: ["活动", "38", "分钟，节奏不错"]
  },
  g: {
    name: "游戏化进度",
    tone: "任务、等级、连续性",
    greeting: "今日任务已刷新，保持连续训练",
    todayTitle: "上肢关卡 02",
    focus: "XP +180",
    intensity: "连胜保护",
    equipment: "家庭装备",
    coach: "完成 4 个主动作即可保住连续记录，不必硬撑满量。",
    planLine: "第 3 周任务图 · 连续 5 天",
    profileLine: "Lv.8 · 连续训练 5 天",
    accentMetric: ["经验", "+180", "完成后升到 Lv.9"]
  },
  h: {
    name: "极客仪表盘",
    tone: "恢复、负荷、趋势优先",
    greeting: "恢复与负荷信号已同步",
    todayTitle: "负荷控制训练",
    focus: "LOAD HRV RPE",
    intensity: "Zone 2-3",
    equipment: "DB / BAND",
    coach: "当前急慢性负荷比正常，今天保持容量，不做极限组。",
    planLine: "训练负荷模型 · 7 日滚动",
    profileLine: "数据模式 · HealthKit 已连接",
    accentMetric: ["HRV", "58", "较均值 +4ms"]
  }
};

function currentTheme() {
  return themes[activeTheme] || themes.a;
}

function shell(content) {
  const theme = currentTheme();
  return `
    <section class="page">
      <div class="theme-ribbon">
        <span>${theme.name}</span>
        <strong>${theme.tone}</strong>
      </div>
      ${content}
    </section>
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

function themeSignal() {
  const theme = currentTheme();
  const labels = {
    a: ["首屏主按钮可见", "HealthKit 不阻塞训练", "动作不超过 6 个"],
    b: ["热身 4 分钟", "循环节奏 3 轮", "完成后拉伸"],
    c: ["RPE 6.5", "目标容量 4.8k", "休息 75s"],
    d: ["AI 已解释计划", "疼痛反馈会降级", "可一键替换动作"],
    e: ["主项优先", "最后一组试探", "动作质量第一"],
    f: ["低压力完成", "肩颈友好", "保留恢复空间"],
    g: ["XP +180", "连续 5 天", "完成 4 项保星"],
    h: ["HRV +4ms", "ACWR 正常", "不做极限组"]
  };

  return `
    <section class="signal-strip" aria-label="${theme.name} 关键信号">
      ${(labels[activeTheme] || labels.a).map((item) => `<span>${item}</span>`).join("")}
    </section>
  `;
}

function renderToday() {
  const theme = currentTheme();
  return shell(`
    ${header(theme.greeting, "今日训练", "日")}
    <article class="card today-card">
      <div class="card-topline">
        <span class="pill">${theme.focus}</span>
        <span class="status-pill">预计 32 分钟</span>
      </div>
      <h3 class="workout-title">${theme.todayTitle}</h3>
      <div class="workout-meta">
        <span class="tag">6 个动作</span>
        <span class="tag">${theme.intensity}</span>
        <span class="tag">${theme.equipment}</span>
      </div>
      <button class="primary-button" type="button" data-page="player">开始训练</button>
      <div class="mini-actions">
        <button class="secondary-button" type="button">一键缩短</button>
        <button class="secondary-button" type="button">调整器械</button>
      </div>
    </article>

    ${themeSignal()}

    <h3 class="section-title">今日活动</h3>
    <section class="metrics-grid" aria-label="健康摘要">
      ${metric(...theme.accentMetric)}
      ${metric("能量", activeTheme === "e" ? "426" : "318", activeTheme === "f" ? "千卡，不需要追高" : "千卡，节奏正常")}
      ${metric(activeTheme === "h" ? "静息心率" : "心率", activeTheme === "h" ? "61" : "72", activeTheme === "d" ? "略高，建议慢热身" : "次/分，适合训练")}
    </section>

    <h3 class="section-title">教练建议</h3>
    <p class="coach-note">${theme.coach}</p>

    <h3 class="section-title">动作预览</h3>
    <section class="exercise-list">
      ${exercise("1", activeTheme === "f" ? "肩颈舒缓热身" : "肩部环绕热身", "2 组 · 每组 40 秒", "热身")}
      ${exercise("2", activeTheme === "e" ? "哑铃卧推" : "跪姿俯卧撑", "3 组 · 10 次", activeTheme === "g" ? "任务" : "胸")}
      ${exercise("3", "哑铃推举", "3 组 · 8 次", activeTheme === "h" ? "RPE" : "肩")}
      ${exercise("4", "弹力带划船", "3 组 · 12 次", "背")}
    </section>
  `);
}

function renderPlan() {
  const theme = currentTheme();
  const days = [
    ["一", "06", theme.todayTitle, `${theme.focus} · 32 分钟`, activeTheme === "g" ? "已得星" : "已完成"],
    ["二", "07", activeTheme === "e" ? "主动恢复" : "恢复拉伸", "髋、背部 · 15 分钟", "休息"],
    ["三", "08", activeTheme === "h" ? "下肢负荷控制" : "下肢稳定", "臀腿、核心 · 28 分钟", "未开始"],
    ["四", "09", activeTheme === "g" ? "轻任务" : "轻活动", "步行、拉伸 · 20 分钟", "可选"],
    ["五", "10", activeTheme === "e" ? "全身力量" : "全身循环", "全身 · 30 分钟", "未开始"]
  ];

  return shell(`
    ${header(theme.planLine, "本周计划", "换")}
    <section class="date-strip" aria-label="周视图日期条">
      ${["03", "04", "05", "06", "07", "08", "09"]
        .map((day, index) => `<button class="date-chip ${index === 3 ? "is-selected" : ""}" type="button">周${["五", "六", "日", "一", "二", "三", "四"][index]}<span>${day}</span></button>`)
        .join("")}
    </section>

    <article class="card">
      <div class="row-between">
        <div>
          <strong>${activeTheme === "d" ? "AI 调整依据" : activeTheme === "g" ? "本周任务目标" : "目标与频率"}</strong>
          <div class="row-subtitle">${activeTheme === "h" ? "负荷比正常 · 每周 3 次 · 单次 30 分钟" : "塑形 · 每周 3 次 · 每次 30 分钟"}</div>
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
    <button class="primary-button" type="button" style="margin-top:10px">${activeTheme === "d" ? "让 AI 重新解释计划" : "重新生成计划"}</button>
  `);
}

function renderPlayer() {
  const theme = currentTheme();
  return shell(`
    <section class="player-page">
      <div class="progress-line">
        <span class="pill">第 2 / 6 个动作</span>
        <span class="status-pill">${activeTheme === "g" ? "本关剩余 24 分钟" : "剩余约 24 分钟"}</span>
      </div>
      <div class="progress-track" aria-label="训练进度"><div class="progress-fill"></div></div>

      <article class="player-panel">
        <p class="eyebrow">${activeTheme === "h" ? "目标：RPE 6-7 · 休息 75s" : "目标肌群：肩部、核心"}</p>
        <h2 class="exercise-title">${activeTheme === "e" ? "坐姿推举" : "哑铃推举"}</h2>
        <div class="workout-meta">
          <span class="tag">${activeTheme === "d" ? "AI 建议坐姿" : "坐姿更稳定"}</span>
          <span class="tag">${activeTheme === "g" ? "完成得 45 XP" : "保留 2 次余力"}</span>
        </div>
        <button class="secondary-button" type="button">查看动作说明</button>

        <div class="set-table" aria-label="组记录表">
          ${[1, 2, 3]
            .map(
              (set, index) => `
                <div class="set-row">
                  <span class="set-label">第 ${set} 组</span>
                  <input class="set-input" type="text" inputmode="decimal" value="${activeTheme === "e" ? (index === 0 ? "12" : "10") : (index === 0 ? "6" : "5")} kg" aria-label="重量" />
                  <input class="set-input" type="text" inputmode="numeric" value="${index === 2 ? "8" : "10"} 次" aria-label="次数" />
                  <button class="done-button" type="button" aria-label="完成第 ${set} 组">✓</button>
                </div>
              `
            )
            .join("")}
        </div>
      </article>

      <article class="player-panel timer-card">
        <p class="eyebrow">${activeTheme === "h" ? "恢复计时 · 心率回落后继续" : "组间休息"}</p>
        <div class="timer-value">${activeTheme === "c" || activeTheme === "h" ? "01:15" : "01:00"}</div>
        <div class="mini-actions">
          <button class="secondary-button" type="button">暂停</button>
          <button class="secondary-button" type="button">跳过休息</button>
        </div>
      </article>

      <div class="player-actions">
        <button class="secondary-button" type="button">上一个</button>
        <button class="ghost-button" type="button">跳过</button>
        <button class="primary-button" type="button">${activeTheme === "g" ? "完成本项" : "下一个"}</button>
      </div>
    </section>
  `);
}

function renderData() {
  const theme = currentTheme();
  return shell(`
    ${header(activeTheme === "g" ? "本周已获得 520 XP" : "这周已经完成 2 次训练", activeTheme === "h" ? "训练仪表盘" : "训练数据", "筛")}
    <section class="metrics-grid">
      ${metric(activeTheme === "g" ? "本周星数" : "本周训练", activeTheme === "g" ? "6" : "2", activeTheme === "g" ? "还差 2 星满周" : "比上周多 1 次")}
      ${metric(activeTheme === "e" ? "训练吨位" : "总容量", activeTheme === "e" ? "4.8t" : "4.8k", "稳步上升")}
      ${metric(activeTheme === "h" ? "负荷比" : "平均疲劳", activeTheme === "h" ? "0.92" : "6.5", activeTheme === "h" ? "处于安全区间" : "强度合适")}
    </section>

    <h3 class="section-title">${activeTheme === "g" ? "任务完成趋势" : "训练次数趋势"}</h3>
    <article class="chart-panel">
      <div class="chart-head">
        <strong>最近 6 周</strong>
        <span class="status-pill">${activeTheme === "h" ? "负荷稳定" : "目标每周 3 次"}</span>
      </div>
      <div class="bar-chart" aria-label="训练次数柱状图">
        ${[46, 70, 38, 84, 62, 78].map((height, index) => `<div class="bar" style="height:${height}%"><span>${index + 1}周</span></div>`).join("")}
      </div>
      <p class="chart-note">${activeTheme === "d" ? "AI 判断最近两周完成率提升，可维持当前计划。" : "最近两周训练更稳定，可以继续保持当前频率。"}</p>
    </article>

    <article class="chart-panel">
      <div class="chart-head">
        <strong>${activeTheme === "h" ? "恢复信号" : "容量趋势"}</strong>
        <span class="status-pill">${activeTheme === "f" ? "轻微上升" : "上肢 +12%"}</span>
      </div>
      <div class="line-chart" aria-label="容量趋势图">
        ${[35, 54, 46, 74, 66].map((height) => `<div class="line-dot" style="margin-bottom:${height}px"></div>`).join("")}
      </div>
      <p class="chart-note">${theme.coach}</p>
    </article>

    <article class="chart-panel">
      <div class="chart-head">
        <strong>身体与活动</strong>
        <span class="status-pill">HealthKit 已连接</span>
      </div>
      <div class="row-between">
        <div>
          <div class="metric-value">${activeTheme === "h" ? "58ms" : "67.8 kg"}</div>
          <div class="row-subtitle">${activeTheme === "h" ? "HRV 高于近 7 日均值" : "体重 14 天内波动正常"}</div>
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
  const theme = currentTheme();
  return shell(`
    ${header("个人资料与权限", "我的", "设")}
    <article class="profile-head">
      <div class="avatar">${activeTheme === "h" ? "H" : activeTheme === "g" ? "8" : "林"}</div>
      <div>
        <h3>${activeTheme === "g" ? "林同学 Lv.8" : "林同学"}</h3>
        <p>${theme.profileLine}</p>
      </div>
    </article>

    <article class="subscription-band">
      <div class="row-between">
        <div>
          <h3>${activeTheme === "d" ? "AI Coach Pro" : "FitCoach Pro"}</h3>
          <p>${activeTheme === "h" ? "解锁负荷模型、恢复分析和高级趋势。" : "解锁 AI 周计划、自动调整训练量和深度复盘。"}</p>
        </div>
        <span class="pill">${activeTheme === "g" ? "奖励中" : "试用中"}</span>
      </div>
    </article>

    <section class="settings-list">
      ${[
        ["HealthKit 权限", "步数、活动能量、心率和训练写入", "已连接"],
        [activeTheme === "g" ? "任务提醒" : "训练提醒", activeTheme === "g" ? "连续记录保护提醒 19:30" : "周一、周三、周五 19:30", "开启"],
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

function isDistinctTheme() {
  return ["d", "e", "f", "g", "h"].includes(activeTheme);
}

function renderTodayV2() {
  if (!isDistinctTheme()) {
    return renderToday();
  }

  const theme = currentTheme();
  const views = {
    d: `
      ${header("AI 已完成今日判断", "私教工作台", "AI")}
      <section class="ai-console">
        <article class="ai-hero">
          <div>
            <p class="eyebrow">今日决策</p>
            <h3>${theme.todayTitle}</h3>
            <p>${theme.coach}</p>
          </div>
          <span>74</span>
        </article>
        <div class="decision-grid">
          <article><strong>训练负荷</strong><span>降 8%</span><p>恢复一般，避免追重。</p></article>
          <article><strong>风险提示</strong><span>肩部</span><p>推举改坐姿更稳。</p></article>
          <article><strong>替换策略</strong><span>可用</span><p>无哑铃时换弹力带。</p></article>
        </div>
        <button class="primary-button" type="button" data-page="player">按 AI 建议开始</button>
      </section>
      <section class="coach-thread">
        <p><strong>教练：</strong>先做肩部活动度测试，若不舒服直接降级。</p>
        <p><strong>你：</strong>今天只有 20 分钟。</p>
        <p><strong>教练：</strong>保留热身、推举和划船，取消辅助动作。</p>
      </section>
    `,
    e: `
      ${header("力量窗口已开启", "力量训练板", "PR")}
      <section class="strength-board">
        <div class="plate-readout">
          <span>TONNAGE</span>
          <strong>4.8t</strong>
          <small>本周目标 6.2t</small>
        </div>
        <article>
          <p class="eyebrow">主训练</p>
          <h3>${theme.todayTitle}</h3>
          <div class="iron-tags"><span>推</span><span>拉</span><span>核心</span></div>
          <button class="primary-button" type="button" data-page="player">进入力量日</button>
        </article>
      </section>
      <section class="rack-list">
        ${["哑铃卧推 3x10", "坐姿推举 3x8", "弹力带划船 3x12", "平板支撑 3x40s"].map((item) => `<div><span></span><strong>${item}</strong><em>质量优先</em></div>`).join("")}
      </section>
    `,
    f: `
      ${header("今天不用很猛，完成就很好", "今日练习", "息")}
      <section class="calm-hero">
        <p class="eyebrow">轻力量与体态</p>
        <h3>${theme.todayTitle}</h3>
        <p>${theme.coach}</p>
        <button class="primary-button" type="button" data-page="player">开始温和训练</button>
      </section>
      <section class="wellness-path">
        ${["4 分钟肩颈热身", "12 分钟上肢轻力量", "8 分钟核心稳定", "6 分钟舒缓拉伸"].map((item, index) => `<article><span>${index + 1}</span><strong>${item}</strong><p>可按体感放慢节奏</p></article>`).join("")}
      </section>
    `,
    g: `
      ${header("今日任务已刷新", "上肢关卡 02", "XP")}
      <section class="quest-card">
        <div class="level-row"><strong>Lv.8</strong><span>距离 Lv.9 还差 180 XP</span></div>
        <div class="xp-track"><span style="width:68%"></span></div>
        <h3>${theme.todayTitle}</h3>
        <p>${theme.coach}</p>
        <button class="primary-button" type="button" data-page="player">开始闯关</button>
      </section>
      <section class="quest-map">
        ${["热身节点", "推举挑战", "划船挑战", "核心奖励"].map((item, index) => `<article class="${index === 1 ? "is-current" : ""}"><span>${index + 1}</span><strong>${item}</strong><p>${index === 1 ? "+45 XP" : "待完成"}</p></article>`).join("")}
      </section>
    `,
    h: `
      ${header("恢复与负荷信号已同步", "训练控制台", "LOG")}
      <section class="telemetry-hero">
        <div><span>ACWR</span><strong>0.92</strong><small>安全区间</small></div>
        <div><span>HRV</span><strong>58ms</strong><small>+4ms</small></div>
        <div><span>RPE</span><strong>6.5</strong><small>目标</small></div>
      </section>
      <section class="terminal-panel">
        <p>&gt; load_model: normal</p>
        <p>&gt; recommendation: keep_volume</p>
        <p>&gt; warning: no_failure_sets</p>
      </section>
      <article class="dense-session">
        <h3>${theme.todayTitle}</h3>
        <p>${theme.coach}</p>
        <button class="primary-button" type="button" data-page="player">启动训练协议</button>
      </article>
    `
  };

  return shell(views[activeTheme]);
}

function renderPlanV2() {
  if (!isDistinctTheme()) {
    return renderPlan();
  }

  const theme = currentTheme();
  const planItems = {
    d: ["AI 解释上肢稳定日", "恢复日自动降载", "下肢动作避开高冲击", "周末生成复盘"],
    e: ["推：卧推与推举", "拉：划船与后束", "腿：深蹲模式", "恢复：低强度有氧"],
    f: ["肩颈舒缓", "轻力量", "散步恢复", "体态核心"],
    g: ["主线关卡 02", "支线拉伸", "奖励任务", "周 Boss：全身循环"],
    h: ["负荷维持", "恢复观察", "容量递进", "数据复盘"]
  };

  return shell(`
    ${header(theme.planLine, activeTheme === "g" ? "任务地图" : activeTheme === "h" ? "周期模型" : "本周安排", "换")}
    <section class="layout-${activeTheme}-plan">
      ${planItems[activeTheme].map((item, index) => `
        <article>
          <span>${index + 1}</span>
          <div>
            <strong>${item}</strong>
            <p>${["周一 · 32 分钟", "周二 · 15 分钟", "周三 · 28 分钟", "周五 · 30 分钟"][index]}</p>
          </div>
          <em>${index === 0 ? "已完成" : "未开始"}</em>
        </article>
      `).join("")}
    </section>
    <button class="primary-button plan-main-action" type="button">${activeTheme === "d" ? "让 AI 重新编排" : activeTheme === "g" ? "查看本周奖励" : "调整本周计划"}</button>
  `);
}

function renderPlayerV2() {
  if (!isDistinctTheme()) {
    return renderPlayer();
  }

  const names = {
    d: "AI 陪练模式",
    e: "力量记录模式",
    f: "舒适训练模式",
    g: "关卡执行中",
    h: "协议执行中"
  };

  return shell(`
    ${header("第 2 / 6 个动作", names[activeTheme], activeTheme === "h" ? "RPE" : "练")}
    <section class="player-${activeTheme}-layout">
      <article class="focus-module">
        <p class="eyebrow">${activeTheme === "h" ? "target: shoulder_press" : "当前动作"}</p>
        <h3>${activeTheme === "e" ? "坐姿推举" : "哑铃推举"}</h3>
        <div class="workout-meta">
          <span class="tag">${activeTheme === "g" ? "+45 XP" : "3 组"}</span>
          <span class="tag">${activeTheme === "h" ? "RPE 6-7" : "保留 2 次余力"}</span>
        </div>
      </article>
      <article class="sets-module">
        ${[1, 2, 3].map((set) => `<div><span>${set}</span><strong>${activeTheme === "e" ? "10kg" : "6kg"}</strong><em>${set === 3 ? "8 次" : "10 次"}</em><button type="button">完成</button></div>`).join("")}
      </article>
      <article class="rest-module">
        <span>${activeTheme === "f" ? "慢慢恢复" : "休息计时"}</span>
        <strong>${activeTheme === "h" ? "01:15" : "01:00"}</strong>
      </article>
      <div class="player-actions">
        <button class="secondary-button" type="button">上一个</button>
        <button class="ghost-button" type="button">跳过</button>
        <button class="primary-button" type="button">${activeTheme === "g" ? "领取 XP" : "下一个"}</button>
      </div>
    </section>
  `);
}

function renderDataV2() {
  if (!isDistinctTheme()) {
    return renderData();
  }

  const title = {
    d: "AI 复盘",
    e: "力量数据",
    f: "身体节奏",
    g: "成长进度",
    h: "遥测数据"
  };

  return shell(`
    ${header(currentTheme().tone, title[activeTheme], "筛")}
    <section class="data-${activeTheme}-summary">
      ${[
        activeTheme === "g" ? ["XP", "520", "本周累计"] : ["训练", "2", "本周完成"],
        activeTheme === "h" ? ["ACWR", "0.92", "负荷安全"] : ["容量", activeTheme === "e" ? "4.8t" : "4.8k", "稳步上升"],
        activeTheme === "f" ? ["体感", "良好", "压力较低"] : ["RPE", "6.5", "强度合适"]
      ].map(([label, value, hint]) => `<article><span>${label}</span><strong>${value}</strong><p>${hint}</p></article>`).join("")}
    </section>
    <section class="visual-report">
      <div class="report-bars">
        ${[46, 70, 38, 84, 62, 78].map((height) => `<span style="height:${height}%"></span>`).join("")}
      </div>
      <article>
        <strong>${activeTheme === "d" ? "AI 解释" : activeTheme === "h" ? "模型解释" : "趋势解释"}</strong>
        <p>${currentTheme().coach}</p>
      </article>
    </section>
  `);
}

function renderProfileV2() {
  if (!isDistinctTheme()) {
    return renderProfile();
  }

  const theme = currentTheme();
  return shell(`
    ${header(theme.name, "我的空间", "设")}
    <section class="profile-${activeTheme}-hero">
      <div class="avatar">${activeTheme === "g" ? "8" : activeTheme === "h" ? "H" : "林"}</div>
      <div>
        <h3>${activeTheme === "g" ? "林同学 Lv.8" : "林同学"}</h3>
        <p>${theme.profileLine}</p>
      </div>
    </section>
    <section class="profile-actions">
      ${[
        activeTheme === "d" ? "AI 记忆与偏好" : "训练偏好",
        "HealthKit 权限",
        activeTheme === "g" ? "奖励与徽章" : "Pro 订阅",
        "隐私与本地数据"
      ].map((item) => `<button type="button"><strong>${item}</strong><span>查看</span></button>`).join("")}
    </section>
  `);
}

function render() {
  const renderers = {
    today: renderTodayV2,
    plan: renderPlanV2,
    player: renderPlayerV2,
    data: renderDataV2,
    profile: renderProfileV2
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
