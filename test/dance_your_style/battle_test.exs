defmodule DanceYourStyle.BattleTest do
  use ExUnit.Case, async: true

  alias DanceYourStyle.Battle

  test "new event starts in lobby with a pending round of 16 match" do
    event = Battle.new_event()
    assert event.phase == :lobby
    assert event.round == :round_of_16
    match = Battle.current_match(event)
    assert match.status == :pending
    assert match.red.name
    assert match.blue.name
  end

  test "voting and locking advances a winner" do
    event =
      Battle.new_event()
      |> Battle.start_event()
      |> Battle.start_voting()
      |> Battle.simulate_votes(10, 3)
      |> Battle.reveal()
      |> Battle.lock_result()

    assert hd(event.history).winner == hd(Battle.new_event().bracket).red
    assert Battle.current_match(event).id != "r16-1"
  end

  test "tie cannot be locked" do
    event =
      Battle.new_event()
      |> Battle.start_event()
      |> Battle.start_voting()
      |> Battle.simulate_votes(5, 5)
      |> Battle.reveal()

    locked = Battle.lock_result(event)
    assert locked.phase == :revealed
    assert Battle.current_match(locked).winner_id == nil
  end
end
