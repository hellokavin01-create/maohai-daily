# 毛孩日常 🐾⭐

一只金毛寻回犬「星星」的养宠物小游戏，SwiftUI 原生 iOS App。

## 玩法

- **场景切换**：小窝 / 花园 / 小镇，背景和装饰随之变化
- **互动**：摸摸（也可以直接点星星）、喂食（花 10 金币）、玩球（赚 15 金币）、休息/叫醒
- **数值系统**：经验、饱足、精神、亲密、快乐、等级、金币
- **成长**：互动涨经验，满 100 经验升一级并奖励 50 金币
- **时间衰减**：饱足和快乐随时间慢慢下降，离线也会衰减（封顶 48 小时），睡觉恢复精神
- **存档**：自动保存在手机本地（UserDefaults），关掉 App 下次打开还在
- **改名**：点星星名字旁边的铅笔可以改名（默认叫星星）

狗狗形象是 SwiftUI 代码绘制的金毛：金黄色长毛、垂耳、浅色胸毛、温顺笑脸、摇尾巴、眨眼睛，项圈上挂着小星星吊坠。没有使用任何外部图片资源。App 图标 PNG 不进仓库，由 `scripts/make_icon.py`（Pillow 绘制金毛头+星星）在 CI 编译前自动生成到 `Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`；本地想预览可运行 `pip install pillow && python3 scripts/make_icon.py`。

## 怎么编译出 IPA（GitHub Actions）

本仓库已经配好 `.github/workflows/build-ipa.yml`，不需要 Mac 电脑：

1. 把本项目推到 GitHub 仓库的 `main` 分支（推送会自动触发编译），或者在仓库页面点 **Actions → Build unsigned IPA → Run workflow** 手动触发。
2. 等几分钟，编译完成后进入那次运行记录，在页面底部 **Artifacts** 里下载 `MaoHaiRiChang-unsigned-ipa`，解压得到 `MaoHaiRiChang.ipa`。

workflow 逻辑：在 `macos-14` runner 上用 `xcodebuild -sdk iphoneos -configuration Release CODE_SIGNING_ALLOWED=NO` 编译出未签名的 `.app`，再手动打包成 `Payload/*.app` 结构的 `.ipa` 上传。

## 怎么签名安装（全能签）

下载到的 IPA 是**未签名**的，不能直接安装，需要用全能签签名：

1. 把 `MaoHaiRiChang.ipa` 传到 iPhone 上（微信文件传输、AirDrop、网盘都行）。
2. 打开全能签，导入这个 IPA，用你的证书签名。签名时 Bundle ID 可以改成你证书对应的（源码里占位的是 `com.kavin.maohai`，签名工具一般会自动处理）。
3. 签名后点安装，桌面上会出现「毛孩日常」图标。
4. 如果打开提示「未受信任的开发者」，去 **设置 → 通用 → VPN 与设备管理** 里信任对应证书。

## 注意事项

- **7 天过期**：个人免费证书签的 App 有效期一般 7 天，过期后打不开，需要用全能签重新签名安装一次。重签不会丢存档（只要 Bundle ID 不变、不要先卸载）。
- **不要卸载再装**：卸载会删掉存档；过期重签时直接覆盖安装即可保留星星的数据。
- 系统要求：iOS 16 及以上。
- 这是个人自用小游戏，未上架 App Store。

## 项目结构

```
MaoHaiRiChang.xcodeproj/          Xcode 工程（手写 pbxproj + 共享 scheme）
MaoHaiRiChang/
  MaoHaiRiChangApp.swift          App 入口
  ContentView.swift               主界面（场景/互动/数值卡）
  GoldenRetrieverView.swift       SwiftUI 绘制的金毛星星（摇尾/眨眼/动画）
  PetStore.swift                  状态、数值、衰减、存档逻辑
  Assets.xcassets/                图标与强调色
.github/workflows/build-ipa.yml   GitHub Actions 编译未签名 IPA
```

## 星星照片版（v2）
- App 显示名「星星日常」，图标为星星正面大头照（MaoHaiRiChang/Resources/xingxing_icon.png，CI 由 scripts/make_icon.py 复制到 AppIcon）。
- 星星形象为真照片抠图伪3D：Resources/xingxing_stand.png / xingxing_sit.png / xingxing_sleep.png。
- 写实背景：Resources/bg_home.jpg / bg_garden.jpg / bg_town.jpg（取自星星照片场景）。
- 以上 7 个二进制文件需单独上传到仓库 MaoHaiRiChang/Resources/ 对应路径后重新编译。
- 布局参考图：顶部标题/金币钻石、场景胶囊+名片、右侧竖排互动按钮、深棕状态卡、底部五 Tab（小窝/散步/毛孩/商店/日常），商店与每日任务可实际运作并存档。
