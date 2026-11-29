# Desktop VR｜PICO 4 と WiVRn

Desktop では WiVRn に PICO 4 を接続し、Steam の VRChat を Proton + xrizer で、WayVR を OpenXR で起動します。ALVR + SteamVR と OyasumiVR は復帰用に使えます。

## 初回の準備

1. Desktop のローカルパスワードを確認し、[適用手順](../../../README.md#日常の更新)の `dry-activate`、`test` を順に手動で実行します。`test` 後は `systemctl status home-manager-see2et.service` と `command -v wayvr-openxr` で Home Manager の適用を確認します。実機 QA を通した構成を `switch` します。
2. `wivrn-server --version` と `sha256sum /run/current-system/sw/share/wivrn/WiVRn-release.apk` を確認します。サーバーと APK は v26.6.2 です。照合先は [WiVRn の公式リリース](https://github.com/WiVRn/WiVRn/releases/tag/v26.6.2)です。PICO の開発者モードと USB デバッグを有効にし、接続先を確認してからユーザーが同梱 APK を SideQuest で導入します。
3. Desktop の有線 LAN（`enp12s0`）と PICO の Wi-Fi を同じ LAN につなぎます。接続には TCP/UDP 9757、検出には Avahi を使います。既存の VRChat 起動オプションを控え、`steamvr-diagnose` で現在の OpenXR selector を確認します。

## 起動

1. 先に VRChat、WayVR、OyasumiVR、ALVR、SteamVR を終了します。Desktop の端末で `systemctl --user start wivrn.service` を実行します。`wivrnctl list-paired` がサーバーに応答してから `wivrn-dashboard` を開きます。
2. PICO で WiVRn を開き、Desktop に接続する前にロビーのマイクアイコンを有効にします。権限の確認が出たらマイクへのアクセスを許可します。初回は Desktop の Dashboard で **Headsets** → **Pair a new headset** を選び、PICO で Desktop を選択して表示された PIN でペアリングします。2 回目からは PICO 側で保存済みの Desktop に接続します。
3. Steam の VRChat → **プロパティ** → **起動オプション**に次を入れます。以前の起動オプションにゲーム引数があれば `%command%` の後ろに残します。互換性ツールは Proton を使い、Steam の起動時に **Launch VRChat in Steam VR Mode** を選びます。この起動オプションは VRChat のプロセスツリーに WiVRn と xrizer を指定します。[Proton の OpenVR 設定処理](https://github.com/ValveSoftware/Proton/blob/proton_11.0/proton)

   ```text
   /run/current-system/sw/bin/vrchat-wivrn %command%
   ```

4. 同じ Desktop セッションで `wayvr-openxr`、またはアプリ一覧の **WayVR (OpenXR)** を起動します。WiVRn の manifest はこの起動プロセスに渡ります。

## 実機 QA

| 項目 | PICO 4 と Desktop で確認すること |
| --- | --- |
| 輝度 | PICO のクイック設定で輝度を変え、WiVRn に戻って反映を確認する。ALVR に戻したときにも、同じ輝度で見え方を比較する。 |
| 72 Hz・映像 | WiVRn の PICO 側 **Settings** → **Refresh rate** で `72` を選ぶ。接続し直し、PICO 側の設定値と `journalctl --user -u wivrn.service -b` のリフレッシュレート・`Encoder configuration` を確認する。`nvenc` の使用、codec、切断や目立つコマ落ちの有無を記録する。 |
| 再生とマイク | 接続後に Desktop の音量設定で WiVRn の出力先を選び、PICO で VRChat の音が聞こえることを確認する。VRChat で WiVRn の入力を選び、発話時の入力レベルを確認する。入力が表示されない場合は [WiVRn のマイクを復旧する](#wivrn-のマイクを復旧する)。 |
| 入力 | VRChat で両手の追従、トリガー、グリップ、スティック、メニューを確認する。WayVR の左 X 二度押しで表示を切り替え、ポインターと選択・スクロールを試す。 |
| デスクトップミラー | WayVR のキーボード上部のタスクバーで三本線メニューを開き、**Add a new mirror overlay** を選ぶ。PipeWire portal で Niri のモニターを選び、画面が更新されることを確認する。保存済みの設定で別の方式が選ばれている場合は、WayVR Dashboard の **Settings** → **Miscellaneous** → **Screen capture method** で **PipeWire GPU** を選んでからミラーを追加する。 |
| 移動・回転 | VRChat のワールド内で左 Y を押したまま手を上下・左右・前後に動かす。右 B を押したまま手の向きを左右に振り、yaw だけが変わることを確認する。各ボタンを離すと操作が止まり、左 Menu の二度押しか WayVR の **Reset playspace** で戻ることを確認する。VRChat のメニュー操作との競合も記録する。 |
| 復帰 | 下記の手順で ALVR に戻し、PICO で映像と両手入力を確認する。`steamvr-diagnose` で WiVRn 起動前の OpenXR selector と一致することを確認する。 |

### WiVRn のマイクを復旧する

マイクを無効にしたままセッションを開始した場合は、WiVRn サーバーを再起動して音声デバイスを作り直します。

1. VRChat と WayVR を終了し、PICO の WiVRn を切断します。ロビーでマイクを有効にし、マイクへのアクセスを許可します。
2. Dashboard からサーバーを直接起動していた場合は、先に Dashboard で停止します。Desktop の端末で `systemctl --user restart wivrn.service` を実行します。
3. PICO を WiVRn に再接続してから VRChat と WayVR を起動し直します。VRChat で WiVRn の入力を選び、発話時の入力レベルを確認します。

## ALVR へ戻す

1. VRChat と WayVR を終了し、PICO の WiVRn を切断して Dashboard を閉じます。`systemctl --user stop wivrn.service` を実行します。Dashboard からサーバーを直接起動した場合は、閉じる前に Dashboard で停止します。
2. Steam UI で VRChat の起動オプションを控えた値へ戻します。WiVRn だけのために変更した音声デバイスも元に戻します。
3. ALVR Dashboard から SteamVR を起動し、`vrserver` と `vrcompositor` の起動後に PICO の ALVR クライアントを接続します。WayVR は `wayvr-openvr` で起動します。従来のプロファイルや SteamVR wrapper の確認は [VR 運用規則](AGENTS.md#alvr-と-steamvr-の前提)を参照してください。

WiVRn の起動にはユーザーの OpenXR selector を切り替える操作が要らないため、復帰時に `steamvr-select-openxr --restore` を実行する必要もありません。構成自体を戻す場合は、実機ユーザーが [NixOS のロールバック手順](../../../README.md#ロールバックnixos)を使います。
