defmodule DanceYourStyle.Battle do
  @moduledoc false

  @beats [
    %{title: "funk break", genre: "funk"},
    %{title: "pop pulse", genre: "pop"},
    %{title: "house groove", genre: "house"},
    %{title: "hip-hop classic", genre: "hip-hop"},
    %{title: "afrobeats swing", genre: "afrobeats"},
    %{title: "garage bounce", genre: "uk garage"},
    %{title: "latin heat", genre: "latin"},
    %{title: "drum and bass rush", genre: "drum and bass"}
  ]

  @dancers [
    %{id: "d1", name: "aya", style: "popping", city: "tokyo"},
    %{id: "d2", name: "milo", style: "hip-hop", city: "paris"},
    %{id: "d3", name: "nox", style: "locking", city: "london"},
    %{id: "d4", name: "sora", style: "house", city: "seoul"},
    %{id: "d5", name: "juno", style: "waacking", city: "new york"},
    %{id: "d6", name: "kian", style: "breaking", city: "berlin"},
    %{id: "d7", name: "rue", style: "krump", city: "los angeles"},
    %{id: "d8", name: "luca", style: "house", city: "milan"},
    %{id: "d9", name: "imani", style: "voguing", city: "johannesburg"},
    %{id: "d10", name: "zane", style: "popping", city: "sydney"},
    %{id: "d11", name: "emi", style: "hip-hop", city: "osaka"},
    %{id: "d12", name: "rio", style: "breaking", city: "sao paulo"},
    %{id: "d13", name: "noa", style: "locking", city: "amsterdam"},
    %{id: "d14", name: "vega", style: "waacking", city: "barcelona"},
    %{id: "d15", name: "ash", style: "krump", city: "chicago"},
    %{id: "d16", name: "sable", style: "house", city: "toronto"}
  ]

  @theme_colors [
    %{id: "ember", label: "ember", hex: "#d9483b"},
    %{id: "cobalt", label: "cobalt", hex: "#2f5bea"},
    %{id: "jade", label: "jade", hex: "#1f8a70"},
    %{id: "amber", label: "amber", hex: "#c98b2f"},
    %{id: "rose", label: "rose", hex: "#c94f7c"},
    %{id: "slate", label: "slate", hex: "#5f6f85"}
  ]

  def new_event do
    bracket = initial_bracket()

    %{
      id: "dys-2026",
      name: "red bull dance your style",
      phase: :lobby,
      round: :round_of_16,
      bracket: bracket,
      current_match_id: hd(bracket).id,
      beats: @beats,
      history: [],
      winner: nil,
      voters: %{},
      theme: %{mode: "system", color: "ember"}
    }
  end

  def dancers, do: @dancers
  def beats, do: @beats
  def theme_colors, do: @theme_colors

  def current_match(%{bracket: bracket, current_match_id: id}) do
    Enum.find(bracket, &(&1.id == id))
  end

  def start_event(%{phase: :lobby} = event) do
    event |> Map.put(:phase, :battle) |> assign_match_beat()
  end

  def start_event(event), do: event

  def start_voting(%{phase: :battle} = event), do: %{event | phase: :voting}
  def start_voting(event), do: event

  def cast_vote(event, voter_id, side, display_name \\ "guest")

  def cast_vote(event, voter_id, side, display_name)
      when side in [:red, :blue] and is_binary(voter_id) do
    with %{phase: :voting} = event <- event,
         match when not is_nil(match) <- current_match(event),
         nil <- get_in(event, [:voters, match.id, voter_id]) do
      key = if(side == :red, do: :red_votes, else: :blue_votes)
      voter = %{id: voter_id, name: clean_name(display_name), side: side, at: now_iso()}

      event
      |> update_match(match.id, Map.update!(match, key, &(&1 + 1)))
      |> put_in([:voters, Access.key(match.id, %{}), voter_id], voter)
    else
      _ -> event
    end
  end

  def cast_vote(event, _voter_id, _side, _display_name), do: event

  def vote(event, side) when side in [:red, :blue],
    do: cast_vote(event, "anon-#{System.unique_integer([:positive])}", side, "guest")

  def vote(event, _), do: event

  def voter_choice(event, voter_id) do
    case current_match(event) do
      nil -> nil
      match -> get_in(event, [:voters, match.id, voter_id, :side])
    end
  end

  def votes_for_match(event, match_id) do
    event.voters
    |> Map.get(match_id, %{})
    |> Map.values()
    |> Enum.sort_by(& &1.at, :desc)
  end

  def reveal(%{phase: :voting} = event), do: %{event | phase: :revealed}
  def reveal(event), do: event

  def lock_result(%{phase: :revealed} = event) do
    case current_match(event) do
      nil ->
        event

      %{red_votes: red, blue_votes: blue} when red == blue ->
        event

      match ->
        winner = if match.red_votes > match.blue_votes, do: match.red, else: match.blue
        loser = if winner.id == match.red.id, do: match.blue, else: match.red
        resolved = %{match | winner_id: winner.id, status: :resolved}

        event
        |> replace_match(resolved)
        |> Map.update!(:history, fn h ->
          [
            %{
              match_id: match.id,
              winner: winner,
              loser: loser,
              round: match.round,
              red_votes: match.red_votes,
              blue_votes: match.blue_votes,
              votes: votes_for_match(event, match.id),
              beat: match.beat
            }
            | h
          ]
        end)
        |> advance(winner)
    end
  end

  def lock_result(event), do: event

  def reset_votes(%{phase: phase} = event) when phase in [:voting, :revealed] do
    case current_match(event) do
      nil ->
        event

      match ->
        event
        |> update_match(match.id, %{
          match
          | red_votes: 0,
            blue_votes: 0,
            status: :voting,
            winner_id: nil
        })
        |> Map.put(:phase, :voting)
        |> put_in([:voters, match.id], %{})
    end
  end

  def reset_votes(event), do: event

  def simulate_votes(event, red_votes, blue_votes)
      when is_integer(red_votes) and is_integer(blue_votes) do
    case current_match(event) do
      nil ->
        event

      match ->
        red_votes = max(red_votes, 0)
        blue_votes = max(blue_votes, 0)
        voters = simulated_voters(match.id, red_votes, blue_votes)

        %{event | phase: :voting}
        |> update_match(match.id, %{match | red_votes: red_votes, blue_votes: blue_votes})
        |> put_in([:voters, match.id], voters)
    end
  end

  def set_theme(event, attrs) when is_map(attrs) do
    mode = normalize_mode(attrs["mode"] || attrs[:mode] || event.theme.mode)
    color = normalize_color(attrs["color"] || attrs[:color] || event.theme.color)
    %{event | theme: %{mode: mode, color: color}}
  end

  def progress(%{bracket: bracket}) do
    total = length(bracket)
    done = Enum.count(bracket, &(&1.status == :resolved))
    %{done: done, total: total}
  end

  def export(event) do
    %{
      exported_at: now_iso(),
      event: %{
        id: event.id,
        name: event.name,
        phase: event.phase,
        round: event.round,
        theme: event.theme,
        winner: event.winner,
        progress: progress(event),
        current_match: export_match(current_match(event), event),
        bracket: Enum.map(event.bracket, &export_match(&1, event)),
        history: Enum.map(event.history, &export_history/1)
      }
    }
  end

  def round_label(:round_of_16), do: "round of 16"
  def round_label(:quarterfinal), do: "quarterfinal"
  def round_label(:semifinal), do: "semifinal"
  def round_label(:final), do: "final"

  def phase_label(:lobby), do: "lobby"
  def phase_label(:battle), do: "battle"
  def phase_label(:voting), do: "crowd vote"
  def phase_label(:revealed), do: "result"
  def phase_label(:finished), do: "winner"

  defp export_match(nil, _event), do: nil

  defp export_match(match, event) do
    %{
      id: match.id,
      round: match.round,
      slot: match.slot,
      status: match.status,
      red: match.red,
      blue: match.blue,
      red_votes: match.red_votes,
      blue_votes: match.blue_votes,
      winner_id: match.winner_id,
      beat: match.beat,
      votes: votes_for_match(event, match.id)
    }
  end

  defp export_history(item) do
    Map.take(item, [:match_id, :winner, :loser, :round, :red_votes, :blue_votes, :votes, :beat])
  end

  defp advance(event, winner) do
    next_pending =
      event.bracket
      |> Enum.filter(&(&1.status == :pending and &1.id != event.current_match_id))
      |> Enum.sort_by(& &1.slot)
      |> List.first()

    cond do
      event.round == :final ->
        %{event | phase: :finished, winner: winner}

      next_pending ->
        event
        |> Map.put(:current_match_id, next_pending.id)
        |> Map.put(:phase, :battle)
        |> assign_match_beat()

      true ->
        build_next_round(event, winner)
    end
  end

  defp build_next_round(event, last_winner) do
    next_round = next_round(event.round)

    winners =
      event.bracket
      |> Enum.filter(&(&1.round == event.round and &1.status == :resolved))
      |> Enum.sort_by(& &1.slot)
      |> Enum.map(fn m -> Enum.find([m.red, m.blue], &(&1.id == m.winner_id)) end)
      |> Kernel.++([last_winner])
      |> Enum.uniq_by(& &1.id)

    new_matches =
      winners
      |> Enum.chunk_every(2)
      |> Enum.with_index(1)
      |> Enum.map(fn {[red, blue], idx} ->
        %{
          id: "#{next_round}-#{idx}",
          round: next_round,
          slot: idx,
          red: red,
          blue: blue,
          red_votes: 0,
          blue_votes: 0,
          beat: nil,
          status: :pending,
          winner_id: nil
        }
      end)

    first = hd(new_matches)

    %{
      event
      | bracket: event.bracket ++ new_matches,
        round: next_round,
        current_match_id: first.id,
        phase: :battle
    }
    |> assign_match_beat()
  end

  defp next_round(:round_of_16), do: :quarterfinal
  defp next_round(:quarterfinal), do: :semifinal
  defp next_round(:semifinal), do: :final
  defp next_round(:final), do: :final

  defp assign_match_beat(event) do
    case current_match(event) do
      nil ->
        event

      match ->
        update_match(event, match.id, %{
          match
          | beat: Enum.random(@beats),
            status: :battle,
            red_votes: 0,
            blue_votes: 0,
            winner_id: nil
        })
    end
  end

  defp update_match(event, match_id, updated), do: replace_match(event, %{updated | id: match_id})

  defp replace_match(event, updated) do
    %{
      event
      | bracket: Enum.map(event.bracket, fn m -> if m.id == updated.id, do: updated, else: m end)
    }
  end

  defp initial_bracket do
    @dancers
    |> Enum.chunk_every(2)
    |> Enum.with_index(1)
    |> Enum.map(fn {[red, blue], idx} ->
      %{
        id: "r16-#{idx}",
        round: :round_of_16,
        slot: idx,
        red: red,
        blue: blue,
        red_votes: 0,
        blue_votes: 0,
        beat: nil,
        status: :pending,
        winner_id: nil
      }
    end)
  end

  defp normalize_mode(mode) when mode in ["system", "light", "dark"], do: mode
  defp normalize_mode(_), do: "system"

  defp normalize_color(color) do
    if Enum.any?(@theme_colors, &(&1.id == color)), do: color, else: "ember"
  end

  defp clean_name(name) do
    name
    |> to_string()
    |> String.trim()
    |> String.slice(0, 24)
    |> case do
      "" -> "guest"
      n -> n
    end
  end

  defp simulated_voters(match_id, red_votes, blue_votes) do
    _total = red_votes + blue_votes
    sides = List.duplicate(:red, red_votes) ++ List.duplicate(:blue, blue_votes)
    sides = Enum.shuffle(sides)
    stamp = DateTime.utc_now() |> DateTime.truncate(:second)

    sides
    |> Enum.with_index(1)
    |> Map.new(fn {side, idx} ->
      id = "sim-#{match_id}-#{idx}"
      at = stamp |> DateTime.add(idx, :second) |> DateTime.to_iso8601()

      {id,
       %{
         id: id,
         name: "audience-#{String.pad_leading(Integer.to_string(idx), 3, "0")}",
         side: side,
         at: at
       }}
    end)
  end

  defp now_iso, do: DateTime.utc_now() |> DateTime.truncate(:second) |> DateTime.to_iso8601()
end
