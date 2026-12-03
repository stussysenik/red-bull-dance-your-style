defmodule DanceYourStyleWeb.StageLive do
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
     |> assign(:page_title, "stage")}
  end

  @impl true
  def handle_info({:event_updated, event}, socket), do: {:noreply, assign(socket, :event, event)}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :match, Battle.current_match(assigns.event))

    ~H"""
    <Layouts.app flash={@flash} full_width event_theme={@event.theme} current_role={@current_role}>
      <div class="mx-auto max-w-[1120px] px-6 py-10 sm:py-14">
        <div class="grid gap-10 lg:grid-cols-[1fr_320px] lg:gap-16">
          <section aria-labelledby="stage-title">
            <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">live battle</p>
            <h1
              id="stage-title"
              class="mt-4 max-w-4xl text-[40px] font-medium leading-[0.95] tracking-[-0.045em] text-ink sm:text-[72px]"
            >
              red bull dance your style
            </h1>
            <p class="mt-5 max-w-2xl text-[15px] leading-7 text-ink-muted sm:text-base">
              one-on-one street dance. unpredictable tracks. the crowd decides every round.
            </p>

            <div class="mt-10 border-y border-line">
              <div class="flex items-center justify-between gap-4 py-4 text-[13px] text-ink-muted">
                <span>{Battle.round_label(@event.round)}</span>
                <span>{Battle.phase_label(@event.phase)}</span>
              </div>

              <%= if @event.phase == :finished do %>
                <div class="py-16 sm:py-20">
                  <p class="text-[13px] text-ink-muted">winner</p>
                  <p class="mt-3 text-[56px] font-medium leading-none tracking-[-0.05em] text-ink sm:text-[88px]">
                    {@event.winner.name}
                  </p>
                  <p class="mt-4 text-[15px] text-ink-muted">
                    {@event.winner.style} · {@event.winner.city}
                  </p>
                </div>
              <% else %>
                <div class="grid gap-0 py-8 sm:py-10 lg:grid-cols-[1fr_auto_1fr] lg:items-end lg:gap-8">
                  <.dancer_card
                    dancer={@match && @match.red}
                    side="red"
                    color="red"
                    winner={@match && @match.winner_id == @match.red.id}
                    revealed={@event.phase in [:revealed, :finished]}
                  />
                  <div class="py-6 text-center text-[13px] tracking-[0.08em] text-ink-subtle lg:py-0 lg:pb-8">
                    vs
                  </div>
                  <.dancer_card
                    dancer={@match && @match.blue}
                    side="blue"
                    color="blue"
                    align="right"
                    winner={@match && @match.winner_id == @match.blue.id}
                    revealed={@event.phase in [:revealed, :finished]}
                  />
                </div>
              <% end %>
            </div>

            <div class="mt-8 grid gap-8 sm:grid-cols-3">
              <.fact label="track" value={track_value(@match)} />
              <.fact label="format" value="1v1 · 2 rounds" />
              <.fact label="decision" value="crowd vote" />
            </div>

            <div class="mt-10 flex gap-4 text-sm">
              <.link
                navigate={~p"/bracket"}
                class="text-ink-muted underline underline-offset-4 hover:text-ink"
              >
                bracket
              </.link>
              <.link
                :if={@match}
                navigate={~p"/battles/#{@match.id}"}
                class="text-ink-muted underline underline-offset-4 hover:text-ink"
              >
                battle detail
              </.link>
            </div>
          </section>

          <aside class="lg:border-l lg:border-line lg:pl-16" aria-labelledby="vote-title">
            <p id="vote-title" class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">
              crowd vote
            </p>
            <%= if @match && @event.phase != :finished do %>
              <div class="mt-6 space-y-6">
                <.vote_meter
                  label={@match.red.name}
                  votes={@match.red_votes}
                  total={@match.red_votes + @match.blue_votes}
                  active={@event.phase == :revealed and @match.winner_id == @match.red.id}
                  color="red"
                />
                <.vote_meter
                  label={@match.blue.name}
                  votes={@match.blue_votes}
                  total={@match.red_votes + @match.blue_votes}
                  active={@event.phase == :revealed and @match.winner_id == @match.blue.id}
                  color="blue"
                />
              </div>
              <div class="mt-8 border-t border-line pt-6 text-[13px] leading-6 text-ink-muted">
                <p :if={@event.phase == :lobby}>waiting for the battle to start.</p>
                <p :if={@event.phase == :battle}>dancers are on the floor. voting opens next.</p>
                <p :if={@event.phase == :voting}>
                  vote for rhythm, movement, creativity, and charisma.
                </p>
                <p :if={@event.phase == :revealed}>result locked in by the crowd.</p>
              </div>
            <% else %>
              <div class="mt-6 border-t border-line pt-6">
                <p class="text-[15px] text-ink-muted">event complete.</p>
              </div>
            <% end %>

            <div class="mt-10 border-t border-line pt-6">
              <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">recent winners</p>
              <ul class="mt-4 space-y-3">
                <li
                  :for={item <- Enum.take(@event.history, 5)}
                  class="flex items-baseline justify-between gap-4 text-sm"
                >
                  <span class="text-ink">{item.winner.name}</span>
                  <span class="text-ink-subtle">{Battle.round_label(item.round)}</span>
                </li>
                <li :if={@event.history == []} class="text-sm text-ink-subtle">
                  no rounds decided yet.
                </li>
              </ul>
            </div>
          </aside>
        </div>
      </div>
    </Layouts.app>
    """
  end

  attr :dancer, :map, default: nil
  attr :side, :string, required: true
  attr :color, :string, required: true
  attr :align, :string, default: "left"
  attr :winner, :boolean, default: false
  attr :revealed, :boolean, default: false

  def dancer_card(assigns) do
    ~H"""
    <div class={["min-w-0", @align == "right" && "lg:text-right"]}>
      <p class={[
        "text-[13px]",
        @color == "red" && "text-red-side",
        @color == "blue" && "text-blue-side"
      ]}>
        {@side}
      </p>
      <p class="mt-3 text-[34px] font-medium leading-none tracking-[-0.04em] text-ink sm:text-[52px]">
        {if @dancer, do: @dancer.name, else: "waiting"}
      </p>
      <p :if={@dancer} class="mt-3 text-sm text-ink-muted">{@dancer.style} · {@dancer.city}</p>
      <p
        :if={@winner and @revealed}
        class={[
          "mt-3 text-[13px]",
          @color == "red" && "text-red-side",
          @color == "blue" && "text-blue-side"
        ]}
      >
        crowd winner
      </p>
    </div>
    """
  end

  attr :label, :string, required: true
  attr :value, :string, required: true

  def fact(assigns) do
    ~H"""
    <div>
      <p class="text-[13px] text-ink-muted">{@label}</p>
      <p class="mt-2 text-[15px] text-ink">{@value}</p>
    </div>
    """
  end

  attr :label, :string, required: true
  attr :votes, :integer, required: true
  attr :total, :integer, required: true
  attr :active, :boolean, default: false
  attr :color, :string, required: true

  def vote_meter(assigns) do
    pct = if assigns.total == 0, do: 0, else: round(assigns.votes / assigns.total * 100)
    assigns = assign(assigns, :pct, pct)

    ~H"""
    <div>
      <div class="flex items-baseline justify-between gap-4 text-sm">
        <span class={[
          @active && @color == "red" && "text-red-side",
          @active && @color == "blue" && "text-blue-side",
          !@active && "text-ink-muted"
        ]}>
          {@label}
        </span>
        <span class="tabular-nums text-ink-muted">{@votes}</span>
      </div>
      <div class="mt-2 h-px bg-line" aria-hidden="true">
        <div
          class={[
            "h-px transition-all duration-200 ease-out",
            @color == "red" && "bg-red-side",
            @color == "blue" && "bg-blue-side"
          ]}
          style={"width: #{@pct}%"}
        >
        </div>
      </div>
    </div>
    """
  end

  defp track_value(nil), do: "waiting for dj"
  defp track_value(%{beat: nil}), do: "waiting for dj"
  defp track_value(%{beat: beat}), do: "#{beat.title} · #{beat.genre}"
end
