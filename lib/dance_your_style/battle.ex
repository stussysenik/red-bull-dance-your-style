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

  @roster [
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
    %{id: "d16", name: "sable", style: "house", city: "toronto"},
    %{id: "d17", name: "kei", style: "popping", city: "kyoto"},
    %{id: "d18", name: "remy", style: "hip-hop", city: "marseille"},
    %{id: "d19", name: "sol", style: "house", city: "lisbon"},
    %{id: "d20", name: "tala", style: "waacking", city: "manila"},
    %{id: "d21", name: "nico", style: "breaking", city: "rome"},
    %{id: "d22", name: "aria", style: "locking", city: "stockholm"},
    %{id: "d23", name: "zen", style: "krump", city: "detroit"},
    %{id: "d24", name: "mika", style: "voguing", city: "helsinki"},
    %{id: "d25", name: "leo", style: "popping", city: "mexico city"},
    %{id: "d26", name: "sky", style: "hip-hop", city: "atlanta"},
    %{id: "d27", name: "ren", style: "house", city: "taipei"},
    %{id: "d28", name: "finn", style: "breaking", city: "dublin"},
    %{id: "d29", name: "nia", style: "waacking", city: "lagos"},
    %{id: "d30", name: "omar", style: "locking", city: "cairo"},
    %{id: "d31", name: "yuki", style: "popping", city: "sapporo"},
    %{id: "d32", name: "bea", style: "house", city: "buenos aires"},
    %{id: "d33", name: "jax", style: "hip-hop", city: "houston"},
    %{id: "d34", name: "luz", style: "breaking", city: "bogota"},
    %{id: "d35", name: "koda", style: "krump", city: "oakland"},
    %{id: "d36", name: "ivy", style: "voguing", city: "miami"},
    %{id: "d37", name: "max", style: "locking", city: "vienna"},
    %{id: "d38", name: "suki", style: "waacking", city: "bangkok"},
    %{id: "d39", name: "ori", style: "popping", city: "tel aviv"},
    %{id: "d40", name: "hana", style: "house", city: "oslo"},
    %{id: "d41", name: "cyrus", style: "hip-hop", city: "toronto"},
    %{id: "d42", name: "jin", style: "breaking", city: "busan"},
    %{id: "d43", name: "mara", style: "krump", city: "cape town"},
    %{id: "d44", name: "pax", style: "locking", city: "prague"},
    %{id: "d45", name: "elle", style: "waacking", city: "paris"},
    %{id: "d46", name: "ronin", style: "popping", city: "kyiv"},
    %{id: "d47", name: "sage", style: "house", city: "austin"},
    %{id: "d48", name: "toby", style: "breaking", city: "manchester"},
    %{id: "d49", name: "zara", style: "hip-hop", city: "dubai"},
    %{id: "d50", name: "kye", style: "voguing", city: "new orleans"},
    %{id: "d51", name: "uma", style: "locking", city: "mumbai"},
    %{id: "d52", name: "dex", style: "krump", city: "philadelphia"},
    %{id: "d53", name: "lena", style: "waacking", city: "warsaw"},
    %{id: "d54", name: "fox", style: "popping", city: "vancouver"},
    %{id: "d55", name: "rio2", style: "house", city: "rio de janeiro"},
    %{id: "d56", name: "noor", style: "breaking", city: "casablanca"},
    %{id: "d57", name: "ace", style: "hip-hop", city: "seattle"},
    %{id: "d58", name: "mimi", style: "voguing", city: "singapore"},
    %{id: "d59", name: "hugo", style: "locking", city: "madrid"},
    %{id: "d60", name: "kali", style: "krump", city: "nairobi"},
    %{id: "d61", name: "vera", style: "waacking", city: "bucharest"},
    %{id: "d62", name: "oz", style: "popping", city: "melbourne"},
    %{id: "d63", name: "dane", style: "house", city: "copenhagen"},
    %{id: "d64", name: "luna", style: "breaking", city: "santiago"}
  ]

  @theme_colors [
    %{id: "ember", label: "ember", hex: "#d9483b"},
    %{id: "cobalt", label: "cobalt", hex: "#2f5bea"},
    %{id: "jade", label: "jade", hex: "#1f8a70"},
    %{id: "amber", label: "amber", hex: "#c98b2f"},
    %{id: "rose", label: "rose", hex: "#c94f7c"},
    %{id: "slate", label: "slate", hex: "#5f6f85"}
  ]

  def new_event(participant_count \\ 16)
  def new_event(opts) when is_list(opts), do: new_event(Keyword.get(opts, :participants, 16))

  def new_event(participant_count) when is_integer(participant_count) do
    count = participant_count |> max(2) |> min(64)
    dancers = build_dancers(count)
    plan = bracket_plan(count)
    {round, matches} = initial_round(dancers, plan)

    event = %{
      id: "dys-2026",
      name: "red bull dance your style",
      phase: :lobby,
      round: round,
      bracket: matches,
      current_match_id: nil,
      beats: @beats,
      history: [],
      winner: nil,
      voters: %{},
      theme: %{mode: "system", color: "ember"},
      participant_count: count,
      bracket_plan: plan
    }

    event
    |> resolve_byes()
    |> ensure_current_match()
  end

  def dancers, do: @roster
  def beats, do: @beats
  def theme_colors, do: @theme_colors

  def current_match(%{bracket: bracket, current_match_id: nil}), do: first_playable(bracket)

  def current_match(%{bracket: bracket, current_match_id: id}),
    do: Enum.find(bracket, &(&1.id == id))

  def normalize_event(event) when is_map(event) do
    bracket =
      (event[:bracket] || event["bracket"] || [])
      |> Enum.map(fn m -> Map.put_new(m, :order, Map.get(m, :slot, 0)) end)

    count = event[:participant_count] || event["participant_count"] || 16

    event
    |> Map.put(:bracket, bracket)
    |> Map.put(:participant_count, count)
    |> Map.put_new(:bracket_plan, bracket_plan(count))
  end

  def normalize_event(event), do: event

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
         false <- bye_match?(match),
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
        if bye_match?(match) do
          event
        else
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
  end

  def reset_votes(event), do: event

  def simulate_votes(event, red_votes, blue_votes)
      when is_integer(red_votes) and is_integer(blue_votes) do
    case current_match(event) do
      nil ->
        event

      match ->
        if bye_match?(match) do
          event
        else
          red_votes = max(red_votes, 0)
          blue_votes = max(blue_votes, 0)
          voters = simulated_voters(match.id, red_votes, blue_votes)

          %{event | phase: :voting}
          |> update_match(match.id, %{match | red_votes: red_votes, blue_votes: blue_votes})
          |> put_in([:voters, match.id], voters)
        end
    end
  end

  def set_theme(event, attrs) when is_map(attrs) do
    mode = normalize_mode(attrs["mode"] || attrs[:mode] || event.theme.mode)
    color = normalize_color(attrs["color"] || attrs[:color] || event.theme.color)
    %{event | theme: %{mode: mode, color: color}}
  end

  def progress(%{bracket: bracket}) do
    playable = Enum.reject(bracket, &bye_match?/1)
    total = length(playable)
    done = Enum.count(playable, &(&1.status == :resolved))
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
        participant_count: Map.get(event, :participant_count, 16),
        bracket_plan:
          Map.get(event, :bracket_plan, bracket_plan(Map.get(event, :participant_count, 16))),
        current_match: export_match(current_match(event), event),
        bracket: Enum.map(event.bracket, &export_match(&1, event)),
        history: Enum.map(event.history, &export_history/1)
      }
    }
  end

  def round_label(:final), do: "final"
  def round_label(:semifinal), do: "semifinal"
  def round_label(:quarterfinal), do: "quarterfinal"
  def round_label(:round_of_16), do: "round of 16"

  def round_label(round) when is_atom(round) do
    case Atom.to_string(round) do
      "round_of_" <> n -> "round of #{n}"
      other -> String.replace(other, "_", " ")
    end
  end

  def round_label(other), do: to_string(other)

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
    event = propagate_winner(event, event.current_match_id, winner)

    next_pending =
      event.bracket
      |> Enum.filter(
        &(&1.status == :pending and &1.id != event.current_match_id and not bye_match?(&1) and
            not tbd_match?(&1))
      )
      |> Enum.sort_by(&match_order/1)

    cond do
      event.round == :final ->
        %{event | phase: :finished, winner: winner}

      next_pending != [] ->
        next = hd(next_pending)

        event
        |> Map.put(:current_match_id, next.id)
        |> Map.put(:phase, :battle)
        |> assign_match_beat()

      true ->
        build_next_round(event, winner)
    end
  end

  defp propagate_winner(event, match_id, winner) do
    placeholder = "winner #{match_id}"
    tid = "tbd-#{match_id}"

    bracket =
      Enum.map(event.bracket, fn m ->
        cond do
          m.id == match_id -> m
          m.red.id == tid or m.red.name == placeholder -> %{m | red: winner}
          m.blue.id == tid or m.blue.name == placeholder -> %{m | blue: winner}
          true -> m
        end
      end)

    %{event | bracket: bracket}
  end

  defp tbd_match?(%{red: %{id: "tbd-" <> _}}), do: true
  defp tbd_match?(%{blue: %{id: "tbd-" <> _}}), do: true
  defp tbd_match?(_), do: false

  defp build_next_round(event, last_winner) do
    current_round_matches =
      event.bracket |> Enum.filter(&(&1.round == event.round)) |> Enum.sort_by(& &1.slot)

    winners =
      current_round_matches
      |> Enum.map(fn m -> Enum.find([m.red, m.blue], &(&1 && &1.id == m.winner_id)) end)
      |> Enum.reject(&is_nil/1)

    winners = if last_winner in winners, do: winners, else: winners ++ [last_winner]
    winners = Enum.uniq_by(winners, & &1.id)

    cond do
      length(winners) <= 1 ->
        %{event | phase: :finished, winner: List.first(winners) || last_winner}

      true ->
        next_round = round_name(length(winners))
        existing = Enum.filter(event.bracket, &(&1.round == next_round))

        if existing != [] do
          # prebuilt round (play-in -> main); fill placeholders and continue
          event = %{event | round: next_round}
          event = fill_round_placeholders(event, next_round, winners)

          next =
            event.bracket
            |> Enum.filter(
              &(&1.round == next_round and &1.status in [:pending, :battle, :voting, :revealed] and
                  not bye_match?(&1) and not tbd_match?(&1))
            )
            |> Enum.sort_by(&match_order/1)
            |> List.first()

          cond do
            next ->
              event
              |> Map.put(:current_match_id, next.id)
              |> Map.put(:phase, :battle)
              |> assign_match_beat()

            true ->
              build_next_round(event, last_winner)
          end
        else
          start_order = (Enum.map(event.bracket, &match_order/1) |> Enum.max(fn -> 0 end)) + 1

          new_matches =
            winners
            |> Enum.chunk_every(2)
            |> Enum.with_index()
            |> Enum.map(fn {pair, idx} ->
              build_match(next_round, idx + 1, start_order + idx, pair)
            end)

          {new_matches, auto_winners} = resolve_bye_matches(new_matches)

          event =
            Enum.reduce(
              auto_winners,
              %{event | bracket: event.bracket ++ new_matches, round: next_round},
              fn {match, winner}, acc ->
                acc
                |> Map.update!(:history, fn h ->
                  [
                    %{
                      match_id: match.id,
                      winner: winner,
                      loser: bye_dancer(),
                      round: match.round,
                      red_votes: 0,
                      blue_votes: 0,
                      votes: [],
                      beat: nil,
                      kind: :bye
                    }
                    | h
                  ]
                end)
              end
            )

          next_playable = first_playable(new_matches)

          cond do
            next_playable ->
              event
              |> Map.put(:current_match_id, next_playable.id)
              |> Map.put(:phase, :battle)
              |> assign_match_beat()

            auto_winners != [] ->
              {last_bye_match, last_bye_winner} = List.last(auto_winners)
              advance(%{event | current_match_id: last_bye_match.id}, last_bye_winner)

            true ->
              %{event | phase: :finished, winner: last_winner}
          end
        end
    end
  end

  defp fill_round_placeholders(event, round, winners) do
    matches = event.bracket |> Enum.filter(&(&1.round == round)) |> Enum.sort_by(& &1.slot)
    # fill tbd placeholders by winner order
    {updated, _} =
      Enum.map_reduce(matches, winners, fn m, ws ->
        {m2, ws2} = fill_match_tbd(m, ws)
        {m2, ws2}
      end)

    Enum.reduce(updated, event, fn m, acc -> replace_match(acc, m) end)
  end

  defp fill_match_tbd(match, winners) do
    {red, winners} =
      if tbd_dancer?(match.red), do: {hd(winners), tl(winners)}, else: {match.red, winners}

    {blue, winners} =
      if tbd_dancer?(match.blue) and winners != [],
        do: {hd(winners), tl(winners)},
        else: {match.blue, winners}

    {%{match | red: red, blue: blue}, winners}
  end

  defp tbd_dancer?(%{id: "tbd-" <> _}), do: true
  defp tbd_dancer?(_), do: false

  defp assign_match_beat(event) do
    case current_match(event) do
      nil ->
        event

      match ->
        if bye_match?(match) or match.status == :resolved do
          event
        else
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
  end

  defp update_match(event, match_id, updated), do: replace_match(event, %{updated | id: match_id})

  defp replace_match(event, updated) do
    %{
      event
      | bracket: Enum.map(event.bracket, fn m -> if m.id == updated.id, do: updated, else: m end)
    }
  end

  def bracket_plan(n) when is_integer(n) and n >= 2 do
    p = highest_pow2(n)
    play_in = n - p
    byes = 2 * p - n
    main_size = if play_in == 0, do: p, else: p
    total = n - 1

    %{
      n: n,
      p: p,
      play_in_matches: play_in,
      byes: byes,
      main_bracket_size: main_size,
      total_matches: total
    }
  end

  def bracket_plan(_), do: bracket_plan(2)

  defp initial_round(dancers, %{play_in_matches: 0, p: p}) do
    round = round_name(p)

    matches =
      dancers
      |> Enum.chunk_every(2)
      |> Enum.with_index(1)
      |> Enum.map(fn {pair, idx} -> build_match(round, idx, idx, pair) end)

    {round, matches}
  end

  defp initial_round(dancers, %{byes: b, play_in_matches: m, p: p}) do
    play_in_round = :play_in
    bye_seeds = Enum.take(dancers, b)
    play_in_seeds = Enum.drop(dancers, b)

    play_in_matches =
      0..(m - 1)
      |> Enum.map(fn i ->
        left = Enum.at(play_in_seeds, i)
        right = Enum.at(play_in_seeds, length(play_in_seeds) - 1 - i)
        build_match(play_in_round, i + 1, i + 1, [left, right], "winner of play-in #{i + 1}")
      end)

    main_round = round_name(p)
    start_order = m + 1
    # slotting: byes take top seed slots in order; play-in winners fill remaining by play-in order
    slots = build_main_slots(bye_seeds, play_in_matches, p)

    main_matches =
      slots
      |> Enum.chunk_every(2)
      |> Enum.with_index()
      |> Enum.map(fn {pair, idx} ->
        build_match(main_round, idx + 1, start_order + idx, pair)
      end)

    {play_in_round, play_in_matches ++ main_matches}
  end

  defp build_main_slots(bye_seeds, play_in_matches, p) do
    # Standard: seed 1 gets bye slot 1, seed 2 gets bye slot 2 etc; play-in winners placed as lowest remaining seeds.
    # For simplicity and clarity, preserve seed order: byes first, then play-in winner placeholders in play-in order.
    bye_slots = Enum.map(bye_seeds, & &1)

    play_in_slots =
      Enum.map(play_in_matches, fn m ->
        %{id: "tbd-#{m.id}", name: "winner #{m.order}", style: "tbd", city: "-"}
      end)

    (bye_slots ++ play_in_slots) |> Enum.take(p)
  end

  defp build_match(round, slot, order, [red, blue]), do: match_map(round, slot, order, red, blue)

  defp build_match(round, slot, order, [red]),
    do: match_map(round, slot, order, red, bye_dancer())

  defp build_match(round, slot, order, [red, blue], _label),
    do: match_map(round, slot, order, red, blue)

  defp match_map(round, slot, order, red, blue) do
    %{
      id: "#{round}-#{slot}",
      round: round,
      slot: slot,
      order: order,
      red: red,
      blue: blue,
      red_votes: 0,
      blue_votes: 0,
      beat: nil,
      status: :pending,
      winner_id: nil
    }
  end

  defp resolve_byes(event) do
    {bracket, auto_winners} = resolve_bye_matches(event.bracket)

    event =
      Enum.reduce(auto_winners, %{event | bracket: bracket}, fn {match, winner}, acc ->
        acc
        |> Map.update!(:history, fn h ->
          [
            %{
              match_id: match.id,
              winner: winner,
              loser: bye_dancer(),
              round: match.round,
              red_votes: 0,
              blue_votes: 0,
              votes: [],
              beat: nil,
              kind: :bye
            }
            | h
          ]
        end)
      end)

    case first_playable(event.bracket) do
      nil ->
        winner =
          auto_winners
          |> List.last()
          |> case do
            {_, w} -> w
            _ -> nil
          end

        %{event | phase: :finished, winner: winner}

      _ ->
        event
    end
  end

  defp resolve_bye_matches(matches) do
    Enum.map_reduce(matches, [], fn match, acc ->
      cond do
        bye_match?(match) and is_nil(match.winner_id) ->
          winner = if match.red.id == "bye", do: match.blue, else: match.red
          resolved = %{match | winner_id: winner.id, status: :resolved}
          {resolved, acc ++ [{resolved, winner}]}

        true ->
          {match, acc}
      end
    end)
  end

  defp first_playable(bracket) do
    bracket
    |> Enum.filter(&(&1.status in [:pending, :battle, :voting, :revealed] and not bye_match?(&1)))
    |> Enum.sort_by(&match_order/1)
    |> List.first()
  end

  defp ensure_current_match(%{phase: :finished} = event), do: event

  defp ensure_current_match(event) do
    case current_match(event) do
      %{status: status} = match
      when status in [:pending, :battle, :voting, :revealed] and not is_nil(match) ->
        if bye_match?(match), do: pick_next(event), else: %{event | current_match_id: match.id}

      _ ->
        pick_next(event)
    end
  end

  defp pick_next(event) do
    case first_playable(event.bracket) do
      nil -> %{event | current_match_id: nil}
      match -> %{event | current_match_id: match.id}
    end
  end

  defp bye_match?(%{red: %{id: "bye"}}), do: true
  defp bye_match?(%{blue: %{id: "bye"}}), do: true
  defp bye_match?(_), do: false

  defp match_order(match), do: Map.get(match, :order) || Map.get(match, :slot) || 0

  defp bye_dancer, do: %{id: "bye", name: "bye", style: "-", city: "-"}

  defp round_name(n) when n <= 2, do: :final
  defp round_name(n) when n <= 4, do: :semifinal
  defp round_name(n) when n <= 8, do: :quarterfinal
  defp round_name(n) when n <= 16, do: :round_of_16
  defp round_name(n), do: String.to_atom("round_of_#{next_pow2(n)}")

  defp next_pow2(n), do: next_pow2(n, 1)
  defp next_pow2(n, p) when p >= n, do: p
  defp next_pow2(n, p), do: next_pow2(n, p * 2)

  defp highest_pow2(n), do: highest_pow2(n, 1)
  defp highest_pow2(n, p) when p * 2 > n, do: p
  defp highest_pow2(n, p), do: highest_pow2(n, p * 2)

  defp build_dancers(count) when count <= length(@roster), do: Enum.take(@roster, count)

  defp build_dancers(count) do
    base = @roster

    extra =
      for i <- (length(base) + 1)..count,
          do: %{id: "d#{i}", name: "dancer #{i}", style: "freestyle", city: "world"}

    base ++ extra
  end

  defp normalize_mode(mode) when mode in ["system", "light", "dark"], do: mode
  defp normalize_mode(_), do: "system"

  defp normalize_color(color) do
    if Enum.any?(@theme_colors, &(&1.id == color)), do: color, else: "ember"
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

  defp now_iso, do: DateTime.utc_now() |> DateTime.truncate(:second) |> DateTime.to_iso8601()
end
