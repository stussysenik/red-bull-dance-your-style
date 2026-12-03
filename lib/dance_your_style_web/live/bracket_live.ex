defmodule DanceYourStyleWeb.BracketLive do
  use DanceYourStyleWeb, :live_view

  alias DanceYourStyle.{Battle, EventServer}

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket),
      do: Phoenix.PubSub.subscribe(DanceYourStyle.PubSub, EventServer.topic())

    event = EventServer.get_state()

    {:ok,
     socket
     |> assign(:event, event)
     |> assign(:display_name, session["display_name"])
     |> assign(:current_role, session["role"])
     |> assign(:view_mode, "knockout")
     |> assign(:page_title, "bracket")}
  end

  @impl true
  def handle_info({:event_updated, event}, socket), do: {:noreply, assign(socket, :event, event)}

  @impl true
  def handle_event("set_view", %{"mode" => mode}, socket)
      when mode in ["knockout", "spider", "cards"] do
    {:noreply, assign(socket, :view_mode, mode)}
  end

  @impl true
  def render(assigns) do
    rounds = round_order(assigns.event.bracket)

    bracket =
      Enum.map(rounds, fn round ->
        {round,
         Enum.filter(assigns.event.bracket, &(&1.round == round))
         |> Enum.sort_by(&match_order/1)}
      end)

    assigns = assign(assigns, :rounds, bracket)

    plan =
      Map.get(
        assigns.event,
        :bracket_plan,
        Battle.bracket_plan(Map.get(assigns.event, :participant_count, 16))
      )

    assigns = assign(assigns, :plan, plan)

    ~H"""
    <Layouts.app flash={@flash} event_theme={@event.theme} current_role={@current_role}>
      <div class="flex items-end justify-between gap-6">
        <div>
          <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">bracket</p>
          <h1 class="mt-4 text-[40px] font-medium leading-[0.95] tracking-[-0.045em] text-ink sm:text-[56px]">
            battle spider
          </h1>
          <p class="mt-4 max-w-2xl text-[15px] leading-7 text-ink-muted">
            top {Map.get(@event, :participant_count, 16)} single elimination. play-ins reduce to nearest power of 2; byes reward top seeds. select a battle for vote transparency.
          </p>
        </div>
        <.link
          href={~p"/export/event.json"}
          class="text-sm text-ink-muted underline underline-offset-4 hover:text-ink"
        >
          export json
        </.link>
      </div>

      <div class="mt-8 grid gap-4 border border-line bg-surface p-4 sm:grid-cols-5">
        <.plan_stat label="participants" value={to_string(@plan.n)} />
        <.plan_stat label="main bracket" value={to_string(@plan.p)} />
        <.plan_stat label="play-ins" value={to_string(@plan.play_in_matches)} />
        <.plan_stat label="byes" value={to_string(@plan.byes)} />
        <.plan_stat label="total matches" value={to_string(@plan.total_matches)} />
      </div>

      <div class="mt-6 border border-line p-4">
        <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">bracket formula</p>
        <p class="mt-3 text-sm leading-7 text-ink-muted">
          N={@plan.n}, P={@plan.p} (largest power of 2 ≤ N). play-in matches M=N-P={@plan.play_in_matches}. byes B=2P-N={@plan.byes}. total matches N-1={@plan.total_matches}.
        </p>
        <p class="mt-2 text-sm leading-7 text-ink-muted">
          top {@plan.byes} seeds get byes; remaining seeds play in (highest vs lowest). play-in winners fill main bracket slots.
        </p>
      </div>

      <div class="mt-8 border border-line p-4">
        <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">event replay / order</p>
        <div class="mt-4 space-y-2">
          <.link
            :for={{item, idx} <- Enum.with_index(Enum.reverse(@event.history), 1)}
            navigate={~p"/battles/#{item.match_id}"}
            class="flex items-center justify-between gap-4 border-b border-line py-2 text-sm last:border-b-0 hover:text-ink"
          >
            <span class="text-ink-muted">
              {idx}. battle {item.match_id} · {Battle.round_label(item.round)}
            </span>
            <span class="text-ink">
              {item.winner.name}
              <span class="text-ink-muted">({item.red_votes}-{item.blue_votes})</span>
            </span>
          </.link>
          <p :if={@event.history == []} class="text-sm text-ink-muted">no battles resolved yet.</p>
        </div>
      </div>

      <div class="mt-10">
        <div class="mb-4 flex items-center justify-between gap-4">
          <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">bracket diagram</p>
          <div class="flex gap-2">
            <.button
              phx-click="set_view"
              phx-value-mode="knockout"
              variant={if(@view_mode == "knockout", do: "primary", else: "outline")}
              size="sm"
            >
              knockout
            </.button>
            <.button
              phx-click="set_view"
              phx-value-mode="spider"
              variant={if(@view_mode == "spider", do: "primary", else: "outline")}
              size="sm"
            >
              spider
            </.button>
            <.button
              phx-click="set_view"
              phx-value-mode="cards"
              variant={if(@view_mode == "cards", do: "primary", else: "outline")}
              size="sm"
            >
              cards
            </.button>
          </div>
        </div>

        <div :if={@view_mode == "knockout"} class="overflow-x-auto border border-line bg-surface p-4">
          <div class="min-w-[980px] flex gap-6">
            <section
              :for={{round, matches} <- @rounds}
              class="flex-1 min-w-[180px]"
              aria-label={Battle.round_label(round)}
            >
              <p class="mb-4 text-center text-[13px] font-medium tracking-[0.08em] text-ink-muted">
                {Battle.round_label(round)}
              </p>
              <div class="flex h-full flex-col justify-around gap-5">
                <.link :for={match <- matches} navigate={~p"/battles/#{match.id}"} class="block">
                  <div class={[
                    "border bg-canvas text-[12px]",
                    @event.current_match_id == match.id && "border-accent shadow-sm",
                    @event.current_match_id != match.id && "border-line hover:border-line-strong"
                  ]}>
                    <div class="flex items-center justify-between border-b border-line px-2 py-1 text-[10px] text-ink-subtle">
                      <span>#{match.order}</span><span>{if bye_match?(match), do: "bye", else: match.status}</span>
                    </div>
                    <.knockout_row
                      name={match.red.name}
                      score={match.red_votes}
                      winner={match.winner_id == match.red.id}
                      bye={match.red.id == "bye"}
                      side="red"
                    />
                    <.knockout_row
                      name={match.blue.name}
                      score={match.blue_votes}
                      winner={match.winner_id == match.blue.id}
                      bye={match.blue.id == "bye"}
                      side="blue"
                    />
                  </div>
                </.link>
              </div>
            </section>
          </div>
        </div>

        <div :if={@view_mode == "spider"} class="overflow-x-auto border border-line bg-surface p-4">
          <% {left, center, right} = spider_layout(@rounds) %>
          <div
            class="min-w-[1100px] grid items-start gap-4"
            style="grid-template-columns: 1fr 1fr 240px 1fr 1fr;"
          >
            <div class="space-y-8">
              <.spider_col
                :for={{r, ms} <- left}
                round={r}
                matches={ms}
                current={@event.current_match_id}
              />
            </div>
            <div class="space-y-8 pt-8">
              <.spider_col
                :for={{r, ms} <- spider_mid_left(@rounds)}
                round={r}
                matches={ms}
                current={@event.current_match_id}
              />
            </div>
            <div class="flex flex-col justify-center pt-8">
              <p class="mb-3 text-center text-[12px] font-medium tracking-[0.08em] text-ink-muted">
                final
              </p>
              <.spider_match :for={m <- center} match={m} current={@event.current_match_id == m.id} />
              <div class="mt-6 border border-accent bg-canvas p-4 text-center">
                <p class="text-[11px] text-ink-muted tracking-[0.08em]">champion</p>
                <p class="mt-2 text-xl font-medium text-ink">
                  {(@event.winner && @event.winner.name) || "tbd"}
                </p>
              </div>
            </div>
            <div class="space-y-8 pt-8">
              <.spider_col
                :for={{r, ms} <- spider_mid_right(@rounds)}
                round={r}
                matches={ms}
                current={@event.current_match_id}
              />
            </div>
            <div class="space-y-8">
              <.spider_col
                :for={{r, ms} <- right}
                round={r}
                matches={ms}
                current={@event.current_match_id}
              />
            </div>
          </div>
        </div>

        <div :if={@view_mode == "cards"} class="overflow-x-auto">
          <div
            class="grid min-w-[980px] gap-6"
            style={"grid-template-columns: repeat(#{max(length(@rounds),1)}, minmax(0,1fr));"}
          >
            <section :for={{round, matches} <- @rounds} aria-label={Battle.round_label(round)}>
              <p class="mb-4 text-[13px] font-medium tracking-[0.08em] text-ink-muted">
                {Battle.round_label(round)}
              </p>
              <div class="space-y-4">
                <.link
                  :for={match <- matches}
                  navigate={~p"/battles/#{match.id}"}
                  class={[
                    "block border px-4 py-3 transition",
                    @event.current_match_id == match.id && "border-accent bg-surface",
                    @event.current_match_id != match.id &&
                      "border-line hover:border-line-strong bg-surface"
                  ]}
                >
                  <div class="flex items-center justify-between gap-4 text-[13px] text-ink-muted">
                    <span>battle {match.order}</span>
                    <span>{if bye_match?(match), do: "bye", else: match.status}</span>
                  </div>
                  <div class="mt-3 space-y-2 text-sm">
                    <.bracket_row
                      dancer={match.red}
                      votes={match.red_votes}
                      winner={match.winner_id == match.red.id}
                      color="red"
                    />
                    <.bracket_row
                      dancer={match.blue}
                      votes={match.blue_votes}
                      winner={match.winner_id == match.blue.id}
                      color="blue"
                    />
                  </div>
                </.link>
                <div
                  :if={matches == []}
                  class="border border-dashed border-line px-4 py-6 text-sm text-ink-subtle"
                >
                  awaiting winners
                </div>
              </div>
            </section>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  attr :label, :string, required: true
  attr :value, :string, required: true

  defp plan_stat(assigns) do
    ~H"""
    <div>
      <p class="text-[13px] text-ink-muted">{@label}</p>
      <p class="mt-2 text-[22px] font-medium leading-none tracking-[-0.02em] text-ink">{@value}</p>
    </div>
    """
  end

  attr :name, :string, required: true
  attr :score, :integer, required: true
  attr :winner, :boolean, required: true
  attr :bye, :boolean, required: true
  attr :side, :string, required: true

  defp knockout_row(assigns) do
    ~H"""
    <div class={[
      "flex items-center justify-between gap-2 px-2 py-1.5",
      @winner && @side == "red" && "bg-red-side/10 text-red-side",
      @winner && @side == "blue" && "bg-blue-side/10 text-blue-side",
      !@winner && "text-ink"
    ]}>
      <span class={["truncate", @bye && "text-ink-subtle"]}>{@name}</span>
      <span class={["tabular-nums", @winner && "font-medium", !@winner && "text-ink-muted"]}>
        {if @bye, do: "-", else: @score}
      </span>
    </div>
    """
  end

  attr :round, :any, required: true
  attr :matches, :list, required: true
  attr :current, :any, required: true

  defp spider_col(assigns) do
    ~H"""
    <section>
      <p class="mb-3 text-center text-[12px] font-medium tracking-[0.08em] text-ink-muted">
        {Battle.round_label(@round)}
      </p>
      <div class="flex flex-col justify-around gap-4">
        <.spider_match :for={m <- @matches} match={m} current={@current == m.id} />
      </div>
    </section>
    """
  end

  attr :match, :map, required: true
  attr :current, :boolean, required: true

  defp spider_match(assigns) do
    ~H"""
    <.link navigate={~p"/battles/#{@match.id}"} class="block">
      <div class={[
        "border bg-canvas text-[11px]",
        @current && "border-accent shadow-sm",
        !@current && "border-line hover:border-line-strong"
      ]}>
        <div class="flex items-center justify-between border-b border-line px-2 py-1 text-[10px] text-ink-subtle">
          <span>#{@match.order}</span><span>{if bye_match?(@match), do: "bye", else: @match.status}</span>
        </div>
        <.knockout_row
          name={@match.red.name}
          score={@match.red_votes}
          winner={@match.winner_id == @match.red.id}
          bye={@match.red.id == "bye"}
          side="red"
        />
        <.knockout_row
          name={@match.blue.name}
          score={@match.blue_votes}
          winner={@match.winner_id == @match.blue.id}
          bye={@match.blue.id == "bye"}
          side="blue"
        />
      </div>
    </.link>
    """
  end

  attr :dancer, :map, required: true
  attr :votes, :integer, required: true
  attr :winner, :boolean, required: true
  attr :color, :string, required: true

  def bracket_row(assigns) do
    ~H"""
    <div class="flex items-center justify-between gap-3">
      <span class={[
        "truncate",
        @winner && @color == "red" && "text-red-side",
        @winner && @color == "blue" && "text-blue-side",
        @dancer.id == "bye" && "text-ink-subtle",
        !@winner && @dancer.id != "bye" && "text-ink"
      ]}>
        {@dancer.name}
      </span>
      <span class="tabular-nums text-ink-muted">{if @dancer.id == "bye", do: "-", else: @votes}</span>
    </div>
    """
  end

  defp round_order(bracket) do
    bracket
    |> Enum.map(& &1.round)
    |> Enum.uniq()
    |> Enum.sort_by(fn r ->
      bracket
      |> Enum.filter(&(&1.round == r))
      |> Enum.map(&match_order/1)
      |> Enum.min(fn -> 0 end)
    end)
  end

  defp match_order(match), do: Map.get(match, :order) || Map.get(match, :slot) || 0

  defp spider_layout(rounds) do
    case rounds do
      [] ->
        {[], [], []}

      [final] ->
        {[], elem(final, 1), []}

      _ ->
        # last round is final/center
        pre = Enum.drop(rounds, -1)
        {final_round, final_matches} = List.last(rounds)
        # split pre rounds: early on far sides, later near center
        {left, right} = Enum.split(pre, div(length(pre) + 1, 2))

        {Enum.map(left, fn {r, ms} -> {r, Enum.take(ms, div(length(ms) + 1, 2))} end),
         final_matches,
         Enum.map(left, fn {r, ms} -> {r, Enum.drop(ms, div(length(ms) + 1, 2))} end)
         |> Enum.reverse()}
    end
  end

  defp spider_mid_left(rounds) do
    pre = Enum.drop(rounds, -1)

    case pre do
      [] ->
        []

      [_] ->
        []

      _ ->
        {_, rest} = Enum.split(pre, div(length(pre) + 1, 2))
        Enum.map(rest, fn {r, ms} -> {r, Enum.take(ms, div(length(ms) + 1, 2))} end)
    end
  end

  defp spider_mid_right(rounds) do
    pre = Enum.drop(rounds, -1)

    case pre do
      [] ->
        []

      [_] ->
        []

      _ ->
        {_, rest} = Enum.split(pre, div(length(pre) + 1, 2))
        Enum.map(rest, fn {r, ms} -> {r, Enum.drop(ms, div(length(ms) + 1, 2))} end)
    end
  end

  defp bye_match?(%{red: %{id: "bye"}}), do: true
  defp bye_match?(%{blue: %{id: "bye"}}), do: true
  defp bye_match?(_), do: false
end
