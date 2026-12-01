# 邻里 Duo

UIKit + SnapKit 实现的 iPhone Duo 示例。包含社区、消息、邻里购、我的四个 Tab，每个 Tab 使用独立 UINavigationController。

## 运行

1. 用 Xcode 27.1 或更新版本打开 `iPhoneDuoUIKitDemo.xcodeproj`。
2. Scheme 选择 `iPhoneDuoUIKitDemo`，设备选择 iOS 27.1+ 的 iPhone Duo 模拟器。
3. 直接运行。SnapKit 5.7.1 已作为本地 Swift Package 放在 `Vendor/SnapKit`，无需 CocoaPods、无需联网下载依赖。
4. 真机运行时，在 Signing & Capabilities 中选择自己的开发团队。

最低系统版本：iOS 27.1（UIArrangementViewController 的版本要求）。也可在对应系统的 iPad 和普通 iPhone 上运行。

## Lookin 视图调试

已集成 LookinServer 1.2.8，本地 Swift Package 位于 `Vendor/LookinServer`，无需 CocoaPods 或联网下载依赖。

1. 在 Mac 上安装并打开 [Lookin](https://lookin.work/)。
2. 使用 **Debug** 配置运行 Demo。
3. 在 Lookin 中选择运行中的 Demo，查看视图层级、布局约束与视图属性。真机调试时通过 USB 连接 Mac。

服务通过 Objective-C `+load` 自动启动，无需在 AppDelegate 中添加初始化代码。Debug 配置添加 `-ObjC` 链接参数；官方 Package.swift 通过 Debug 编译条件启用服务实现，Release 不启用。上游源码和许可证保留在 Vendor 目录，来源见 `Vendor/LookinServer/UPSTREAM.md`。

## 页面与操作

- **社区**：七里、华谷、领花、梦鼎山等八个社区。支持社区搜索；各社区有独立公告、活动和随机生成的居民留言。导航栏“留言”可发布本地留言，爱心可切换点赞。
- **消息**：六位联系人，支持搜索。每个聊天包含头像、昵称、时间、收发气泡及底部输入框。发送按钮拒绝空白文本，发送后滚动到最新消息；输入框跟随键盘。联系人之间的记录及草稿独立保存。
- **邻里购**：橙色购物首页，包含搜索、八个分类入口、活动横幅及十二件推荐商品；支持关键词和分类筛选、商品详情以及加入购物袋的页面状态演示，不涉及真实交易。
- **我的**：头像、可编辑昵称、ID、IP属地、关注统计，以及浏览记录、收藏、社区入口和双列笔记卡片。所有身份和 IP 属地均为虚构展示数据，不读取真实网络或用户资料。

## 社区搜索

点击社区首页搜索框进入独立搜索页。输入框下方展示四行横向循环滚动的热搜词，支持点击填入搜索、手动横向滑动；页面内容可纵向滚动。搜索范围包含社区名称、简介、公告、活动及初始留言内容，选择结果后打开对应社区详情。

搜索页包含 32 个演示社区（原有 8 个 + 新增 24 个），结果区使用 UICollectionView 瀑布流布局。卡片按各列当前高度分配，显示社区封面、名称、简介与邻居人数；根据可用宽度显示 2～4 列，支持搜索筛选和进入详情。

弹幕在页面离开或应用进入后台时停止；开启“减弱动态效果”或 VoiceOver 时停止自动滚动，仍可手动滑动和点击。

## 资料编辑与搜索工具栏

“我的 → 编辑资料”通过 UIHostingController 展示 SwiftUI 表单，支持选择头像、编辑昵称（最多 20 字）和个人简介（最多 120 字）。编辑使用独立草稿，保存后同步 UIKit 主页和笔记作者名；取消时保留原资料，数据仅在本次运行中保存。

搜索页通过 `toolbarItems` 配置回到顶部、刷新热词、清空搜索三个操作，并开启 UINavigationController 的系统工具栏。Duo 上由 UIKit 根据姿态将这些操作排入竖向栏，内容布局使用局部安全区和键盘布局指南。

## TabBar 3+1 与收起 Demo

主导航使用 UITab，社区、消息、邻里购作为三个常规入口，“我的”通过 `prominentTabIdentifier = "profile"` 单独突出显示。

在“社区详情 → 设置导航栏”弹窗底部点击“Demo · 只显示我的”，关闭弹窗后隐藏系统 TabBar，仅显示“我的”展开按钮，当前页面保持不变。再次点击“我的”恢复 3+1 布局。收起、展开不修改 tabs、selectedTab 或导航路径。

## 控制器代码规范

普通页面继承 `BaseViewController`，由基类按顺序调用：

1. `setupUI()`：添加子视图、配置导航与交互。
2. `makeConstraints()`：统一安装 SnapKit 约束。
3. `loadData()`：绑定 ViewModel 闭包并触发初始数据加载。

子类通过重写这三个方法扩展页面，不重写 `viewDidLoad()`。视图属性使用 `lazy var`；滚动页面通过 `ScrollPageController` 复用滚动视图和内容栈。动态留言、笔记卡片封装为独立视图，内部同样分离视图构建、约束和数据绑定。

Tab、导航、Arrangement 容器保留对应 UIKit 父类；布局由系统容器管理。

## Arrangement 如何切换单双列

```text
UITabBarController
├─ DemoNavigationController
│  └─ AdaptiveArrangementController（社区）
│     ├─ primary：CommunityListController
│     └─ secondary：UINavigationController
│        └─ PlaceholderController / CommunityDetailController
├─ DemoNavigationController
│  └─ AdaptiveArrangementController（消息）
│     ├─ primary：ConversationListController
│     └─ secondary：UINavigationController
│        └─ PlaceholderController / ChatController
├─ DemoNavigationController
│  └─ ShopViewController（邻里购）
└─ DemoNavigationController
   └─ ProfileController
```

- 水平尺寸类别为 regular 且导航容器宽度达到 760pt 时使用双列；更窄时使用单列。判断依据为本窗口的可用宽度，不依赖机型字符串或 UIScreen.main。
- 双列初次出现时，右列安装占位图控制器，不自动选中首条。
- 左列只设置 `width.preferred = .absolute(330)`，保留系统默认宽度范围。半折叠时由 Arrangement 根据折线调整两列；不要用 `width.maximum` 把左列限制在平展宽度，否则可能导致右列内容偏移、裁切。
- 点击左侧：双列时替换右列导航根内容；单列时 push 到所属 Tab 的主导航。
- 双列 → 单列：先取出真实详情，将右列恢复占位根；移除 `.secondary`；再将原详情实例放回主导航。
- 单列 → 双列：先把详情从主栈移除，再安装到右列。原实例保留，聊天输入和页面状态延续。
- Arrangement 仅管理 primary / secondary 的排列，导航历史由 UINavigationController 管理。正在导航转场时，布局迁移等待转场结束。
- Tab 栏和导航按钮在 Duo 上可能由系统移动到侧边；页面内容使用局部安全区，未强制锁定系统栏位置。

## 文件入口

```text
Sources/
├── App/                         App、Scene、四个 Tab 与根 ViewModel
├── Shared/
│   ├── Base/                    页面基类与滚动页面基类
│   ├── Containers/              导航容器与单双列迁栈
│   ├── Data/                    本次运行共用的数据仓库
│   ├── Design/                  主题与 UI 工厂方法
│   ├── Models/                  共用居民模型
│   ├── Controllers/             默认占位页
│   ├── ViewModels/              占位页展示数据
│   └── Views/                   头像、卡片与原生插画
└── Features/
    ├── Community/               社区列表、详情与留言
    ├── Messages/                联系人列表与聊天
    ├── Search/                  搜索、热词与瀑布流
    ├── Shop/                    购物首页与商品详情
    ├── Profile/                 我的主页与笔记
    ├── EditProfile/             SwiftUI 资料编辑
    ├── Records/                 浏览记录、收藏及设置列表
    └── NavigationSettings/      导航栏样式与 Tab 收起 Demo
```

各功能按 `Controllers / Views / ViewModels / Models` 划分；搜索另有 `Layout` 目录。每个 Cell、View、Controller 使用独立文件，控制器中不再定义视图类型。

- **Controller**：构建视图层级、添加约束、绑定回调、处理导航和生命周期。
- **View / Cell**：展示数据、转发点击，不管理页面数据源。
- **ViewModel**：持有页面数据、生成演示数据、筛选和修改状态，通过闭包通知界面更新。
- **DemoStore**：保存跨页面共享的社区留言与会话记录；业务修改由对应 ViewModel 发起。
- **EditProfileViewModel**：通过可观察草稿驱动 SwiftUI 表单，保存通过闭包回传个人主页 ViewModel。

UIKit 页面统一先绑定闭包，再触发加载：

```swift
viewModel.onChange = { [weak self] in
    self?.tableView.reloadData()
}
viewModel.load()
```

数据仍只在本次进程中保留，重启后重新生成。`DemoTests`、`DemoUITests` 保持独立测试目录，本次结构调整未运行构建或测试。

## 构建命令

```sh
xcodebuild -project iPhoneDuoUIKitDemo.xcodeproj \
  -scheme iPhoneDuoUIKitDemo \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

在 Xcode 中选择 Duo 模拟器后按 Command-U，可运行四项 UI 测试和一项 Arrangement 迁栈测试。`DemoTests` 使用独立窗口验证宽窄变化与同一详情实例的往返迁移，不依赖模拟器是否响应旋转请求。占位边界测试需在 Duo 双列内屏运行；半折叠回归时先在 Device Hub 调整折叠角度，再运行 `testPlaceholdersStayInsideSecondaryColumn`。实际内外屏切换可在 Device Hub 中手动检查。

Debug 构建可通过启动参数 `--preview community`、`--preview chat`、`--preview shop`、`--preview profile` 直接预览对应页面；未提供参数时，双列右侧始终从占位页开始。

## 参考

- [Apple UIArrangementViewController](https://developer.apple.com/documentation/uikit/uiarrangementviewcontroller)
- [SnapKit](https://github.com/SnapKit/SnapKit)，MIT License 见 `Vendor/SnapKit/LICENSE`。

## 验证记录

2026-12-02，Xcode 27.2 / iOS Simulator 27.2：

- 模拟器构建通过。
- Duo：社区发布、聊天发送/联系人隔离、个人主页/浏览记录 UI 测试分别通过。
- 普通 iPhone：单列聊天发送及返回测试通过。
- 独立窗口：980pt → 390pt → 980pt，验证 secondary 安装/移除、默认占位、主栈路径以及详情实例一致性，通过。
- 已检查社区、消息、个人主页及初始占位页的 Duo 内屏截图，见 `Screenshots`。

Duo 当前模拟器的方向请求不会自动改变内屏窗口宽度，未将其作为实际折叠验证结果。
