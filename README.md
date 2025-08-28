# BroadwayDemo

ElixirのBroadwayライブラリを使ったシンプルなデータ処理パイプラインのデモアプリケーションです。

## 概要

Broadwayは、Elixirでデータ処理パイプラインを構築するためのライブラリです。このデモでは、メッセージの変換・バッチ処理を通じて、Broadwayの基本的なコンセプトを学ぶことができます。

## アーキテクチャ

```
Producer → Processor → Batcher → Consumer
    ↓         ↓           ↓         ↓
  メッセージ   変換・     バッチ化   最終出力
  生成・受信   処理       (5個ずつ)
```

### パイプラインの構成

- **Producer**: `Broadway.DummyProducer`を使用してメッセージを受信
- **Processor**: メッセージを大文字変換し、タイムスタンプを追加（並行度: 2）
- **Batcher**: 処理済みメッセージを5個ずつバッチ化
- **Consumer**: 最終結果をコンソールに出力

## 実行方法

### 1. 依存関係のインストール

```bash
mix deps.get
```

### 2. アプリケーションの起動

```bash
iex -S mix
```

### 3. テストメッセージの送信

IExコンソールで以下を実行：

```elixir
# 10個のテストメッセージを送信
BroadwayDemo.TestProducer.send_messages(10)

# カスタム数のメッセージ送信
BroadwayDemo.TestProducer.send_messages(20)
```

## 実行例

```
iex(1)> BroadwayDemo.TestProducer.send_messages(10)
Sending 10 test messages to Broadway pipeline...

Processing: %{
  timestamp: ~U[2025-08-28 05:07:50.560000Z], 
  processor: "#PID<0.191.0>", 
  original: "test_message_1", 
  processed: "TEST_MESSAGE_1"
}

Processing: %{
  timestamp: ~U[2025-08-28 05:07:50.650000Z], 
  processor: "#PID<0.192.0>", 
  original: "test_message_2", 
  processed: "TEST_MESSAGE_2"
}

=== Batch processed ===
Batch size: 5
Batch contents:
  - TEST_MESSAGE_1 (processed at 2025-08-28 05:07:50.560000Z)
  - TEST_MESSAGE_2 (processed at 2025-08-28 05:07:50.650000Z)
  - TEST_MESSAGE_3 (processed at 2025-08-28 05:07:50.758000Z)
  - TEST_MESSAGE_4 (processed at 2025-08-28 05:07:50.868000Z)
  - TEST_MESSAGE_5 (processed at 2025-08-28 05:07:50.978000Z)
========================

All messages sent!
:ok
```

## ファイル構成

```
lib/
├── broadway_demo/
│   ├── application.ex      # アプリケーション監視ツリー
│   ├── pipeline.ex         # メインのBroadwayパイプライン
│   └── test_producer.ex    # テスト用メッセージプロデューサー
└── broadway_demo.ex        # モジュールのエントリーポイント
```

## 学習ポイント

### 1. 並行処理
- 2つのプロセッサーが並行してメッセージを処理
- 各プロセッサーは独立したElixirプロセス（PID）として動作

### 2. バックプレッシャー制御
```elixir
processors: [
  default: [
    concurrency: 2,        # 並行プロセッサー数
    min_demand: 5,         # 最小要求数
    max_demand: 10         # 最大要求数
  ]
]
```

### 3. バッチ処理
```elixir
batchers: [
  default: [
    batch_size: 5,         # バッチサイズ
    batch_timeout: 1000,   # タイムアウト（ms）
    concurrency: 1         # バッチャー並行度
  ]
]
```

### 4. Elixirらしい設計
- **耐障害性**: プロセッサーがクラッシュしても他に影響しない
- **スケーラビリティ**: 設定変更で簡単にスケール可能
- **監視ツリー**: OTP Applicationによる適切な監視構造

## カスタマイズ

設定値を変更することで、異なる挙動を試すことができます：

```elixir
# lib/broadway_demo/pipeline.ex
processors: [
  default: [
    concurrency: 4,        # プロセッサー数を増やす
    min_demand: 10,
    max_demand: 20
  ]
],
batchers: [
  default: [
    batch_size: 10,        # バッチサイズを大きくする
    batch_timeout: 2000,   # タイムアウトを長くする
    concurrency: 2         # バッチャーも並行処理
  ]
]
```

## 依存関係

- **broadway**: `~> 1.0` - メインのBroadwayライブラリ
- **gen_stage**: 自動的にインストールされるBroadwayの依存関係

## 次のステップ

このデモをベースに、以下のような拡張が可能です：

1. **実際のメッセージキューとの連携**（RabbitMQ、Apache Kafka等）
2. **データベースへの永続化**
3. **メトリクス・モニタリングの追加**
4. **エラーハンドリングの強化**
5. **複数のバッチャーによる処理分岐**

Broadwayの詳細については、[公式ドキュメント](https://hexdocs.pm/broadway/Broadway.html)を参照してください。