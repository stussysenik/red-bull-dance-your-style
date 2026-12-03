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
     |> assign(:page_title, "bracket")}
  end

  @impl true
  def handle_info({:event_updated, event}, socket), do: {:noreply, assign(socket, :event, event)}

  @impl true
  def render(assigns) do
    rounds = [:round_of_16, :quarterfinal, :semifinal, :final]

    bracket =
      Enum.map(rounds, fn round ->
        {round, Enum.filter(assigns.event.bracket, &(&1.round == round))}
      end)

    assigns = assign(assigns, :rounds, bracket)

    ~H"""
    <Layouts.app flash={@flash} event_theme={@event.theme}>
      <div class="flex items-end justify-between gap-6">
        <div>
          <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">bracket</p>
          <h1 class="mt-4 text-[40px] font-medium leading-[0.95] tracking-[-0.045em] text-ink sm:text-[56px]">
            battle spider
          </h1>
          <p class="mt-4 max-w-2xl text-[15px] leading-7 text-ink-muted">
            automatic bracket progression. select a battle for transparent vote detail.
          </p>
        </div>
        <.link
          href={~p"/export/event.json"}
          class="text-sm text-ink-muted underline underline-offset-4 hover:text-ink"
        >
          export json
        </.link>
      </div>

      <div class="mt-10 overflow-x-auto">
        <div class="grid min-w-[980px] grid-cols-4 gap-6">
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
                  <span>battle {match.slot}</span>
                  <span>{match.status}</span>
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
    </Layouts.app>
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
        !@winner && "text-ink"
      ]}>
        {@dancer.name}
      </span>
      <span class="tabular-nums text-ink-muted">{@votes}</span>
    </div>
    """
  end
end
