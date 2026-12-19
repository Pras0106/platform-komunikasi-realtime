defmodule CollabChat.RateLimiterTest do
  use ExUnit.Case, async: true

  alias CollabChat.RateLimiter

  test "allows messages within limit and blocks when exceeded" do
    user_id = "user-#{System.unique_integer([:positive])}"
    room_id = "room-#{System.unique_integer([:positive])}"

    for _ <- 1..20 do
      assert :ok == RateLimiter.check_rate(user_id, room_id)
    end

    assert {:error, :rate_limited} == RateLimiter.check_rate(user_id, room_id)
  end
end
