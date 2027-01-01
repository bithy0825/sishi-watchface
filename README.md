# 四时 · 朱印历书

Garmin Venu 4 41 mm（`venu441mm`，390 × 390 AMOLED，Connect IQ 6.0+）原生 Monkey C 表盘。设计稿为 [previews/song-ke.html](previews/song-ke.html)，实际运行不使用 HTML、浏览器或演示数据。

![Venu 4 41 mm 模拟器截图](previews/sishi-simulator.png)

## 安装和设置

1. 按下方说明在本机编译。将手表用数据线连接到电脑，在支持侧载的设备上将 **`build/sishi.prg`** 复制到手表的 `GARMIN/APPS/`。无需复制调试文件、测试包或设置 JSON。
2. 安全断开后，在手表的表盘列表中选择「四时 · 朱印历书」。
3. 在手表的表盘设置中点击「点缀色」循环切换古金、青玉和月白，也可以单独切换「亮屏显示秒数」和「休眠保留时分」。默认古金，两个开关都开启。点缀色影响八字、农历、图标、分隔线与回纹；朱印和暖白时间保持不变。

手表菜单与 Connect IQ 应用设置共用 `resources/settings.xml` 的属性。通过商店安装时可在配套应用中配置；本地侧载优先用手表菜单。休眠显示受系统常亮设置和省电策略限制，表盘不会强制点亮屏幕。

## 怎样读四柱

时间下方从左至右依次是 **年柱 · 月柱 · 日柱 · 时柱**。第三组日柱固定为暖白色，其他三组随点缀色变化。年柱以立春交节为界，不以公历元旦或农历春节为界。日柱按手表当地时间在午夜更换，23 点的晚子时仅时柱使用次日日干。例如北京时间 2027 年 1 月 1 日 22:00，显示「丙午 · 庚子 · **庚辰** · 丁亥」。

## 布局与刷新策略

- `source/NewWatchFaceView.mc`：固定坐标绘制，字体和印章仅在初始化时加载。小篆「步」、云纹天气图标和回纹是离线生成的单色字形，以前景色换色。步数按当天设备目标裁剪回纹，目标缺失或为零时回退到 10000 步。
- `source/FaceData.mc`：时间和历法共用一个时间戳，时分秒查表显示。亮屏时由系统调度全屏 `onUpdate`，正常情况下同一分钟只更新秒数；交节、回拨或唤醒时重新检查历法，不重复采样。关闭秒数不会改变系统的回调频率。
- 设备电量和活动数据在亮屏跨分钟或休眠后首次需要时读取。天气来自 Garmin 天气缓存，正常情况下间隔至少 10 分钟，跨日和回拨时刷新。无读数显示 `--`；不主动联网、开启 GPS 或启动计时器。
- 休眠时只绘制低亮度时分，按分钟在两条互不重叠的区域轮换。关闭休眠显示则全黑。休眠不读取天气、健康和历法数据。
- `SolarTermData` 直接索引当月两个 UTC 交节时刻，精确到秒。`LunarData` 在本地日期变化时更新农历和节日，清明、寒食不因闰月跳过；`BaziData` 在换日、换时辰或交节时更新四柱。历表覆盖 2000–2099 年，超出范围时停止显示相关数据。
- `source/FaceSettings.mc`：只在初始化和设置变动时读取属性，表盘绘制不访问持久化存储。

## 构建和测试

安装 JDK 17 和 [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/)，用 SDK Manager 下载 Venu 4 41 mm 设备包。请使用自己的 Connect IQ 开发者签名密钥，切勿提交私钥。普通构建使用已生成的资源，不依赖 Python 或 Node.js。

```bash
export CIQ_HOME="/path/to/connect-iq-sdk"  # SDK 根目录，包含 bin/monkeyc
export PATH="$CIQ_HOME/bin:$PATH"
export CIQ_KEY="/path/to/developer_key.der"
scripts/build.sh                     # 发布版 build/sishi.prg
scripts/build.sh sishi-debug debug   # 带调试信息
scripts/build.sh sishi-test test     # 启用 (:test) 测试
```

在配置好的 SDK 环境中启动模拟器，待窗口就绪后执行 `monkeydo`：

```bash
connectiq
monkeydo build/sishi-test.prg venu441mm -t
monkeydo build/sishi.prg venu441mm
```

测试覆盖跨年、午夜和晚子时、秒级交节与回拨、闰月节日、历表边界、数据刷新频率、步数进度、缺失数据、休眠与唤醒、主题和开关、各模式的离屏绘制。模拟器不能代替真机续航测试。

## 重建资源（可选）

编译直接使用 `resources/` 内已生成文件。修改原图或字体时才需要 Python 依赖（`requirements.txt`）和 Node.js：

```bash
npm ci --prefix tools/render
.venv/bin/python scripts/generate_calendar_font.py  # 宋体、数字、图标、印章和启动图标
.venv/bin/python scripts/generate_seal_font.py      # 小篆节气、明夕与四柱
.venv/bin/python scripts/generate_solar_terms.py
.venv/bin/python scripts/generate_lunar_calendar.py
```

`assets/song-ke/` 保存印章和纹样原图。霞鹜小篆、[Baskervville](https://github.com/google/fonts/tree/main/ofl/baskervville) 和 [Noto Serif SC](https://github.com/google/fonts/tree/main/ofl/notoserifsc)（仅保留日历和风向所用字符）及各自 OFL 许可证在 `assets/` 对应目录。`previews/` 中的定稿及模拟器截图不参与构建。
