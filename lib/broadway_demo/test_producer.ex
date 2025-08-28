defmodule BroadwayDemo.TestProducer do
  @moduledoc """
  テスト用のメッセージプロデューサー
  Broadwayパイプラインにメッセージを送信するためのヘルパーモジュール
  """

  def send_messages(count \\ 10) do
    messages = generate_test_messages(count)
    
    IO.puts("Sending #{count} test messages to Broadway pipeline...")
    
    # DummyProducerにメッセージを送信
    Enum.each(messages, fn message ->
      Broadway.push_messages(BroadwayDemo.Pipeline, [message])
      Process.sleep(100)  # 少し間を空けて送信
    end)
    
    IO.puts("All messages sent!")
  end

  defp generate_test_messages(count) do
    1..count
    |> Enum.map(fn i ->
      %Broadway.Message{
        data: "test_message_#{i}",
        acknowledger: {Broadway.NoopAcknowledger, nil, nil},
        batcher: :default,
        batch_key: :default,
        metadata: %{id: i}
      }
    end)
  end
end