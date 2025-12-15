# 宝宝时光 - Baby Time

一个用于记录宝宝成长点滴的 uni-app 应用,支持多端运行(微信小程序、H5、App等)。

## 📱 功能特性

### 核心功能
- **首页看板**: 展示宝宝信息、快速操作、最近记录和成长统计
- **点点滴滴**: 记录宝宝的每日时刻,支持照片/视频上传、心情选择、日记记录
- **美好时刻**: 以时间线或相册方式浏览所有记录,支持筛选(全部/本月/本周)
- **设置中心**: 配置宝宝信息、WebDAV云端备份、提醒功能等

### 特色亮点
- 🎨 精美的渐变色UI设计
- 📸 支持图片和视频记录
- 📅 时间线和相册两种浏览模式
- 📊 成长数据统计
- 📖 一键生成成长画册
- ☁️ 支持WebDAV云端备份(待实现)
- 💾 本地数据存储,保护隐私

## 🚀 快速开始

### 环境要求
- Node.js 12+
- HBuilderX (推荐) 或 uni-app CLI
- 微信开发者工具 (如需运行小程序)

### 安装步骤

1. **克隆项目**
```bash
git clone <repository-url>
cd baby_time
```

2. **使用 HBuilderX 运行**
   - 打开 HBuilderX
   - 文件 -> 导入 -> 从本地目录导入
   - 选择 `src` 目录
   - 运行 -> 运行到浏览器/微信开发者工具/手机模拟器

3. **使用 CLI 运行**
```bash
# 安装依赖 (如果有 package.json)
npm install

# 运行到H5
npm run dev:h5

# 运行到微信小程序
npm run dev:mp-weixin

# 运行到App
npm run dev:app
```

## 📖 使用说明

### 首次使用

应用内置了演示数据,首次启动会自动初始化:
- 宝宝信息: 小宝 (2024年6月15日出生)
- 6条演示记录,展示不同的心情和场景

### 基本操作

#### 1. 设置宝宝信息
- 进入"设置"页面
- 填写宝宝姓名、出生日期、性别
- 上传宝宝照片
- 点击"保存设置"

#### 2. 记录美好时刻
- 进入"点点滴滴"页面
- 点击"记录新时刻"按钮
- 选择日期和心情
- 上传照片或视频
- 编写心情日记
- 保存记录

#### 3. 浏览时光记录
- 进入"美好时刻"页面
- 切换"时间线"或"相册"视图
- 使用"全部/本月/本周"筛选
- 点击查看详情

#### 4. 生成成长画册
- 在"美好时刻"页面底部
- 点击"生成成长画册"按钮
- 系统会将所有记录整合成画册

### 清除演示数据

如果需要清除演示数据,可以在代码中调用:
```javascript
import { clearDemoData } from '@/utils/initData.js'
clearDemoData()
```

或者直接清除应用数据(在设置或开发者工具中)。

## 📂 项目结构

```
src/
├── App.vue                 # 应用主组件
├── main.js                 # 应用入口
├── manifest.json           # 应用配置
├── pages.json             # 页面路由配置
├── index.html             # H5入口页面
├── pages/                 # 页面目录
│   ├── index/            # 首页
│   │   └── index.vue
│   ├── moments/          # 点点滴滴
│   │   └── moments.vue
│   ├── timeline/         # 美好时刻
│   │   └── timeline.vue
│   └── settings/         # 设置
│       └── settings.vue
├── static/               # 静态资源
│   ├── home.png
│   ├── home-active.png
│   ├── moments.png
│   ├── moments-active.png
│   ├── timeline.png
│   ├── timeline-active.png
│   ├── settings.png
│   └── settings-active.png
└── utils/                # 工具函数
    └── initData.js       # 初始化演示数据
```

## 🎨 技术栈

- **框架**: uni-app (Vue 3)
- **UI**: 原生组件 + 自定义样式
- **存储**: uni.storage (本地存储)
- **多端**: 支持H5、微信小程序、App等

## 📝 数据存储

应用使用 `uni.storage` 进行本地数据存储:

### 存储键值
- `babyTimeSettings`: 应用设置(宝宝信息、WebDAV配置、提醒设置)
- `babyMoments`: 时刻记录列表
- `hasInitDemo`: 是否已初始化演示数据

### 数据结构

**宝宝时刻记录 (Moment)**
```javascript
{
  id: Number,           // 唯一标识
  date: String,         // 日期 (YYYY-MM-DD)
  mood: String,         // 心情 (如 "😊 开心")
  mediaType: String,    // 媒体类型 ("image" | "video")
  mediaUrl: String,     // 媒体URL
  diary: String,        // 日记内容
  createTime: String    // 创建时间 (ISO格式)
}
```

**宝宝信息 (BabyInfo)**
```javascript
{
  name: String,         // 宝宝姓名
  birthDate: String,    // 出生日期 (YYYY-MM-DD)
  genderIndex: Number,  // 性别索引 (0:男, 1:女)
  photo: String         // 宝宝照片URL
}
```

## 🔧 开发计划

### MVP 已完成 ✅
- [x] 基础UI框架
- [x] 首页看板
- [x] 记录添加/编辑/删除
- [x] 时间线浏览
- [x] 相册浏览
- [x] 数据统计
- [x] 演示数据初始化

### 待开发功能
- [ ] WebDAV云端同步功能
- [ ] 详情页面展示
- [ ] 图片压缩优化
- [ ] 视频录制功能
- [ ] 分享功能
- [ ] 导出PDF画册
- [ ] 多宝宝支持
- [ ] 数据导入/导出
- [ ] 主题切换

## 🐛 已知问题

1. 媒体文件目前使用本地临时路径,需要实现持久化存储
2. WebDAV上传功能未实现
3. 视频预览在部分平台可能存在兼容性问题
4. 大量数据时性能需要优化

## 📄 许可证

MIT License

## 👥 贡献

欢迎提交 Issue 和 Pull Request!

## 📞 联系方式

如有问题或建议,请通过以下方式联系:
- 提交 Issue
- 发送邮件

---

**享受记录宝宝成长的每一个美好瞬间! 💕**
