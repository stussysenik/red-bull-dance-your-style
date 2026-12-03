defmodule DanceYourStyle.BattleTest do
  use ExUnit.Case, async: true

  alias DanceYourStyle.Battle

  test "new event starts in lobby with a pending round of 16 match" do
    event = Battle.new_event(16)
    assert event.phase == :lobby
    assert event.round == :round_of_16
    match = Battle.current_match(event)
    assert match.status == :pending
    assert match.order == 1
    assert match.red.name
    assert match.blue.name
  end

  test "voting and locking advances a winner" do
    event =
      Battle.new_event(16)
      |> Battle.start_event()
      |> Battle.start_voting()
      |> Battle.simulate_votes(10, 3)
      |> Battle.reveal()
      |> Battle.lock_result()

    assert hd(event.history).winner == hd(Battle.new_event(16).bracket).red
    assert Battle.current_match(event).id != "round_of_16-1"
  end

  test "tie cannot be locked" do
    event =
      Battle.new_event(16)
      |> Battle.start_event()
      |> Battle.start_voting()
      |> Battle.simulate_votes(5, 5)
      |> Battle.reveal()

    locked = Battle.lock_result(event)
    assert locked.phase == :revealed
    assert Battle.current_match(locked).winner_id == nil
  end

  test "cast_vote records voter and dedupes per match" do
    event = Battle.new_event(16) |> Battle.start_event() |> Battle.start_voting()
    event = Battle.cast_vote(event, "v1", :red, "sam")
    event = Battle.cast_vote(event, "v1", :blue, "sam")
    match = Battle.current_match(event)
    assert match.red_votes == 1
    assert match.blue_votes == 0
    assert Battle.voter_choice(event, "v1") == :red
    assert [%{name: "sam", side: :red}] = Battle.votes_for_match(event, match.id)
  end

  test "export includes bracket and history" do
    event =
      Battle.new_event(16)
      |> Battle.start_event()
      |> Battle.start_voting()
      |> Battle.simulate_votes(4, 2)
      |> Battle.reveal()
      |> Battle.lock_result()

    exported = Battle.export(event)
    assert exported.event.progress.done == 1
    assert is_list(exported.event.bracket)
    assert length(exported.event.history) == 1
  end

  test "supports odd participant counts with play-in formula" do
    event = Battle.new_event(5)
    plan = DanceYourStyle.Battle.bracket_plan(5)
    assert event.participant_count == 5
    assert plan.p == 4
    assert plan.play_in_matches == 1
    assert plan.byes == 3
    assert plan.total_matches == 4
    assert Enum.any?(event.bracket, &(&1.round == :play_in))
    refute Enum.any?(event.bracket, fn m -> m.red.id == "bye" or m.blue.id == "bye" end)
  end

  test "supports top32 template and numbered battles" do
    event = Battle.new_event(32)
    assert event.round == :round_of_32
    assert length(Enum.filter(event.bracket, &(&1.round == :round_of_32))) == 16

    assert Enum.map(Enum.take(Enum.sort_by(event.bracket, & &1.order), 3), & &1.order) == [
             1,
             2,
             3
           ]
  end
end
