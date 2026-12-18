# SpofiPadSpoof

[English](README.md) | **日本語**

![Made with Muse](https://img.shields.io/badge/Made%20with-Muse%20from%20Meta-blueviolet)
![AI Disclosure](https://img.shields.io/badge/AI-vibe--coded-orange)

**iOS 7でSpotifyをiPadモードに偽装！**

## 概要

SpofiPadSpoofは、Spotifyの中だけデバイスモデルをiPad Air（`iPad4,1`）に偽装しつつ、レイアウトはiPhoneのまま保つtweakです。iOS 7＋Spotify v1.8.1で、iPad版無料プランの挙動（シャッフル再生のみではなく、好きな曲を選んで再生）が使えるようになります。

偽装するのはモデルだけで、`userInterfaceIdiom`は偽装しません。そのためSpotifyはiPhone UIのまま表示されます（idiomまで偽装すると、iPhoneの画面に崩れたiPadレイアウトが出てしまいます）。画面サイズ・ネットワーク・ログイン動作には触れず、注入先は`com.spotify.client`のみです。

**このtweakはバイブコーディングで作られています。**重大なバグを含む可能性があるため、**インストールは自己責任でお願いします！**

## 動作環境

- iOS 7.xのみ（脱獄済み、MobileSubstrate必須）。
- fat armv7+arm64（Spotify v1.8.1はarmv7のみのため、実際に注入されるのはarmv7スライスです）。
- 動作確認：iPhone 5S（iOS 7.0.4）、Spotify v1.8.1。

## インストール方法

1. [Releases](../../releases)から`.deb`ファイルをダウンロードし、iFile（または他の.debインストーラー）で端末にインストールします。
2. 端末を**再起動**します（リスプリングではなく再起動）。
3. Spotifyを開きます。既存のログイン状態で再生できない場合は、Spotifyを再インストールし、**このtweakを入れた状態で初回ログイン**してください。再生ルールはログイン時にキャッシュされるようです。
4. 楽しんで！

注意：この時代のSpotifyのUIには、iPad偽装をしても1曲リピートが見当たりませんでした。解放されるのは「好きな曲を選んで再生」です。

## AI使用の開示

このtweakは、生成AIである[Muse from Meta](https://muse.ai/)による**バイブコーディング**で作られました。

## ビルド

[Theos](https://theos.dev/)でビルドします。同梱の`build.sh`は、iOS 7.0をデプロイメントターゲットとするfat armv7+arm64 dylibをビルドし、gzip圧縮の`.deb`にパッケージします（iOS 7時代のdpkgはzstd圧縮のdebを展開できません）。

新しいSDKでiOS 7向けtweakをビルドする際の重要な注意：`-fno-autolink`と`-Wl,-undefined,dynamic_lookup`の併用が**必須**です。iPhoneOS 9.3 SDKのautolinkはFoundationのクラスシンボル（例：`NSURLProtocol`）をCFNetworkに束縛しますが、iOS 7のCFNetworkはそれらをエクスポートしていないため、dyldがログもクラッシュもなく無言でdylibのロードに失敗します。両フラグは`Makefile`に設定済みです。

## ライセンス

このプロジェクトはMITライセンスです。詳細は[LICENSE](LICENSE)をご覧ください。

- このソフトウェアは「現状のまま」提供され、いかなる保証もありません。自己責任でご使用ください。
- デバイスモデルの偽装はSpotifyの利用規約に違反する可能性があり、アカウントに警告や制限がかかる場合があります。自己責任でご使用ください。
- このプロジェクトはSpotify ABと提携・推奨・後援の関係にありません。SpotifyはSpotify ABの商標です。
