defmodule CollabChat.RateLimiter do
  @moduledoc """
  OTP GenServer implementing a sliding-window rate limiter per `{user_id, room_id}`.
  Protects chat rooms from message floods while isolating failures under the root Supervisor.
  """
  use GenServer

  @default_max_messages 20
  @default_window_ms 10_000
  @cleanup_interval_ms 30_000

  # Client API

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @doc """
  Returns `:ok` if the user is within the rate limit for `room_id`,
  or `{:error, :rate_limited}` if exceeded.
  """
  @spec check_rate(String.t(), String.t()) :: :ok | {:error, :rate_limited}
  def check_rate(user_id, room_id) do
    GenServer.call(__MODULE__, {:check_rate, {user_id, room_id}})
  end

  # Server Callbacks

  @impl true
  def init(opts) do
    max_messages = Keyword.get(opts, :max_messages, @default_max_messages)
    window_ms = Keyword.get(opts, :window_ms, @default_window_ms)
    schedule_cleanup()

    {:ok,
     %{
       buckets: %{},
       max_messages: max_messages,
       window_ms: window_ms
     }}
  end

  @impl true
  def handle_call({:check_rate, key}, _from, state) do
    now = System.monotonic_time(:millisecond)
    cutoff = now - state.window_ms

    timestamps =
      state.buckets
      |> Map.get(key, [])
      |> Enum.filter(&(&1 > cutoff))

    if length(timestamps) >= state.max_messages do
      new_buckets = Map.put(state.buckets, key, timestamps)
      {:reply, {:error, :rate_limited}, %{state | buckets: new_buckets}}
    else
      new_buckets = Map.put(state.buckets, key, [now | timestamps])
      {:reply, :ok, %{state | buckets: new_buckets}}
    end
  end

  @impl true
  def handle_info(:cleanup, state) do
    now = System.monotonic_time(:millisecond)
    cutoff = now - state.window_ms

    cleaned_buckets =
      state.buckets
      |> Enum.reduce(%{}, fn {key, timestamps}, acc ->
        active = Enum.filter(timestamps, &(&1 > cutoff))
        if active == [], do: acc, else: Map.put(acc, key, active)
      end)

    schedule_cleanup()
    {:noreply, %{state | buckets: cleaned_buckets}}
  end

  defp schedule_cleanup do
    Process.send_after(self(), :cleanup, @cleanup_interval_ms)
  end
end
