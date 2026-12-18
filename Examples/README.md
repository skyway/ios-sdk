# SkyWay Examples

以下のサンプルアプリを公開しています。

- Room ライブラリを使った Web 会議のサンプル（SimpleConference）
- Room ライブラリを使った映像・音声・データの PubSub（PubSubExample）
- Room ライブラリの VideoProcessor を使った背景ぼかし・バーチャル背景の配信（VideoProcessorExample）
- Room ライブラリの PictureInPictureController を使った Picture in Picture での映像表示（PictureInPictureExample）

それぞれプロジェクトの targets で管理しています。

実行環境は iPhone 実機のみです。Simulator には対応していません。

## 利用方法

`xcodegen` を使って `project.yml` から `SkyWayExample.xcodeproj` を生成する必要があります。`xcodegen` がインストールされていない場合は、以下のコマンドでインストールしてください。

```
$ brew install xcodegen
```

以下のコマンドでプロジェクトを生成してください。

```
$ cd ios-sdk/Examples
$ xcodegen    # project.yml から SkyWayExample.xcodeproj を生成
```

生成された `SkyWayExample.xcodeproj` を開くと、Xcode が自動的に Swift Package Manager の依存関係を解決し、Room SDK を取得します。

[SkyWayCredentials.swift](https://github.com/skyway/ios-sdk/blob/main/Examples/Sources/Common/SkyWayCredentials.swift) にて、`appId` と `secretKey` を記入してください。

実行したいアプリケーションの target を選択して、実機で RUN してください。