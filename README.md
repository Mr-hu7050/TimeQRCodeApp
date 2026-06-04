# AI 时间助手

一个简单的 macOS 桌面应用：

- 启动后显示居中的小窗口
- 点击“查看时间”后显示进度条和 `AI Thinking...`
- 5 秒后进度条走满，弹出二维码
- 二维码固定指向 `https://time.is`
- 兼容 macOS 13.0 及以上系统
- 构建为 Apple Silicon 和 Intel Mac 都可运行的通用应用

## 构建

```sh
./build.sh
```

构建产物在：

```text
build/AI 时间助手.app
```

## 打包发送

```sh
./package.sh
```

打包产物在：

```text
build/AI 时间助手.zip
```

默认构建会使用 adhoc 签名，适合本机测试。发给别人时，macOS 可能仍会提示“无法验证开发者”。

如果你有 Apple Developer ID Application 证书，可以这样构建正式签名版本：

```sh
CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./build.sh
./package.sh
```

正式对外分发还需要用 Apple notarization 公证并 staple，完成后别人打开才不会出现开发者无法验证的提示。

可选公证脚本：

```sh
NOTARY_PROFILE="your-notary-profile" ./notarize.sh
```

或者：

```sh
APPLE_ID="you@example.com" APPLE_TEAM_ID="TEAMID" APP_SPECIFIC_PASSWORD="xxxx-xxxx-xxxx-xxxx" ./notarize.sh
```
