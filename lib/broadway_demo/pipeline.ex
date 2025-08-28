defmodule BroadwayDemo.Pipeline do
  use Broadway

  alias Broadway.Message

  def start_link(_opts) do
    Broadway.start_link(__MODULE__,
      name: __MODULE__,
      producer: [
        module: {Broadway.DummyProducer, []},
        concurrency: 1
      ],
      processors: [
        default: [
          concurrency: 2,
          min_demand: 5,
          max_demand: 10
        ]
      ],
      batchers: [
        default: [
          batch_size: 5,
          batch_timeout: 1000,
          concurrency: 1
        ]
      ]
    )
  end

  def handle_message(_processor, message, _context) do
    # メッセージの内容を変換（大文字化とタイムスタンプ追加）
    data = message.data
    
    transformed_data = %{
      original: data,
      processed: String.upcase("#{data}"),
      timestamp: DateTime.utc_now(),
      processor: "#{inspect(self())}"
    }

    IO.puts("Processing: #{inspect(transformed_data)}")

    message
    |> Message.put_data(transformed_data)
  end

  def handle_batch(_batcher, messages, _batch_info, _context) do
    # バッチ処理：複数のメッセージをまとめて最終処理
    batch_data = Enum.map(messages, & &1.data)
    
    IO.puts("=== Batch processed ===")
    IO.puts("Batch size: #{length(batch_data)}")
    IO.puts("Batch contents:")
    
    Enum.each(batch_data, fn data ->
      IO.puts("  - #{data.processed} (processed at #{data.timestamp})")
    end)
    
    IO.puts("========================")

    messages
  end
end