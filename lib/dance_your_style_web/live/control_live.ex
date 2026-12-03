defmodule DanceYourStyleWeb.ControlLive do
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
     |> assign(:display_name, session["display_name"] || "operator")
     |> assign(:theme_colors, Battle.theme_colors())
     |> assign(:participant_count, to_string(Map.get(event, :participant_count, 16)))
     |> assign(:current_role, session["role"])
     |> assign(:page_title, "control")}
  end

  @impl true
  def handle_info({:event_updated, event}, socket) do
    {:noreply,
     assign(socket,
       event: event,
       participant_count: to_string(Map.get(event, :participant_count, 16))
     )}
  end

  @impl true
  def handle_event("start_event", _, socket),
    do: {:noreply, assign(socket, :event, EventServer.start_event())}

  def handle_event("start_voting", _, socket),
    do: {:noreply, assign(socket, :event, EventServer.start_voting())}

  def handle_event("reveal", _, socket),
    do: {:noreply, assign(socket, :event, EventServer.reveal())}

  def handle_event("lock_result", _, socket),
    do: {:noreply, assign(socket, :event, EventServer.lock_result())}

  def handle_event("reset_votes", _, socket),
    do: {:noreply, assign(socket, :event, EventServer.reset_votes())}

  def handle_event("reset_event", _, socket),
    do: {:noreply, assign(socket, :event, EventServer.reset_event())}

  def handle_event("simulate", _, socket) do
    red = Enum.random(20..120)
    blue = Enum.random(20..120)
    blue = if blue == red, do: blue + 1, else: blue
    {:noreply, assign(socket, :event, EventServer.simulate_votes(red, blue))}
  end

  def handle_event("simulate_event", _, socket) do
    Task.start(fn -> run_simulation() end)
    {:noreply, socket}
  end

  def handle_event("set_theme", %{"mode" => mode, "color" => color}, socket) do
    {:noreply, assign(socket, :event, EventServer.set_theme(%{"mode" => mode, "color" => color}))}
  end

  def handle_event("set_theme", %{"color" => color}, socket) do
    mode = socket.assigns.event.theme.mode
    {:noreply, assign(socket, :event, EventServer.set_theme(%{"mode" => mode, "color" => color}))}
  end

  def handle_event("set_theme", %{"mode" => mode}, socket) do
    color = socket.assigns.event.theme.color
    {:noreply, assign(socket, :event, EventServer.set_theme(%{"mode" => mode, "color" => color}))}
  end

  def handle_event("create_event", %{"count" => count}, socket) do
    count =
      case Integer.parse(to_string(count)) do
        {n, _} -> n
        _ -> 16
      end

    {:noreply, assign(socket, :event, EventServer.create_event(count))}
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :match, Battle.current_match(assigns.event))
    assigns = assign(assigns, :progress, Battle.progress(assigns.event))

    ~H"""
    <Layouts.app flash={@flash} event_theme={@event.theme} current_role={@current_role}>
      <div class="grid gap-10 lg:grid-cols-[1fr_360px] lg:gap-16">
        <section>
          <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">event control</p>
          <h1 class="mt-4 text-[40px] font-medium leading-[0.95] tracking-[-0.045em] text-ink sm:text-[56px]">
            run the battle
          </h1>
          <p class="mt-4 max-w-2xl text-[15px] leading-7 text-ink-muted">
            signed in as {@display_name}. control stage, voting, reveal, bracket progression, and templates.
          </p>

          <div class="mt-10 border-y border-line">
            <div class="flex items-center justify-between gap-4 py-4 text-[13px] text-ink-muted">
              <span>{Battle.round_label(@event.round)}</span>
              <span>{Battle.phase_label(@event.phase)}</span>
            </div>

            <%= if @match && @event.phase != :finished do %>
              <div class="grid gap-8 py-8 sm:grid-cols-2">
                <.control_dancer
                  label="red"
                  dancer={@match.red}
                  votes={@match.red_votes}
                  active={@event.phase == :revealed and @match.winner_id == @match.red.id}
                  color="red"
                />
                <.control_dancer
                  label="blue"
                  dancer={@match.blue}
                  votes={@match.blue_votes}
                  active={@event.phase == :revealed and @match.winner_id == @match.blue.id}
                  color="blue"
                />
              </div>
            <% else %>
              <div class="py-10">
                <p class="text-[13px] text-ink-muted">winner</p>
                <p class="mt-3 text-[48px] font-medium leading-none tracking-[-0.04em]">
                  {@event.winner && @event.winner.name}
                </p>
              </div>
            <% end %>
          </div>

          <% plan =
            Map.get(
              @event,
              :bracket_plan,
              DanceYourStyle.Battle.bracket_plan(Map.get(@event, :participant_count, 16))
            ) %>
          <div class="mt-8 grid gap-8 sm:grid-cols-3">
            <.fact label="track" value={track_value(@match)} />
            <.fact label="progress" value={"#{@progress.done} / #{@progress.total} battles"} />
            <.fact label="template" value={"top #{Map.get(@event, :participant_count, 16)}"} />
          </div>

          <div class="mt-8 border border-line bg-surface p-4">
            <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">bracket plan</p>
            <div class="mt-4 grid gap-4 sm:grid-cols-5">
              <.fact label="N" value={to_string(plan.n)} />
              <.fact label="P" value={to_string(plan.p)} />
              <.fact label="play-ins M" value={to_string(plan.play_in_matches)} />
              <.fact label="byes B" value={to_string(plan.byes)} />
              <.fact label="total N-1" value={to_string(plan.total_matches)} />
            </div>
            <p class="mt-4 text-[13px] leading-6 text-ink-muted">
              N={plan.n}, P={plan.p}. M=N-P={plan.play_in_matches}, B=2P-N={plan.byes}, total={plan.total_matches}.
              <.link navigate={~p"/bracket"} class="underline underline-offset-4 text-ink">
                open bracket diagram
              </.link>
            </p>
          </div>
        </section>

        <aside class="border-t border-line pt-8 lg:border-l lg:border-t-0 lg:pl-16 lg:pt-0">
          <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">knockout template</p>
          <div class="mt-4 space-y-4">
            <form phx-submit="create_event" phx-change="preview_count" class="flex items-end gap-3">
              <div class="flex-1">
                <label for="count" class="mb-2 block text-[13px] text-ink-muted">
                  dancers (2-64, odd/even ok)
                </label>
                <input
                  id="count"
                  name="count"
                  type="number"
                  min="2"
                  max="64"
                  value={@participant_count}
                  class="h-11 w-full border border-line-strong bg-transparent px-3 text-sm text-ink"
                />
              </div>
              <.button type="submit" variant="outline">create</.button>
            </form>
            <div class="flex flex-wrap gap-2">
              <.button
                :for={n <- [4, 8, 16, 32, 64]}
                phx-click="create_event"
                phx-value-count={n}
                variant={
                  if(Map.get(@event, :participant_count, 16) == n, do: "primary", else: "outline")
                }
                size="sm"
              >
                top {n}
              </.button>
            </div>
            <% preview_n =
              case Integer.parse(to_string(@participant_count)) do
                {n, _} -> max(2, min(64, n))
                _ -> 16
              end %>
            <% preview = DanceYourStyle.Battle.bracket_plan(preview_n) %>
            <p class="mt-4 text-[13px] leading-6 text-ink-muted">
              preview top {preview.n}: P={preview.p}, play-ins={preview.play_in_matches}, byes={preview.byes}, total={preview.total_matches}
            </p>
          </div>

          <p class="mt-10 text-[13px] font-medium tracking-[0.08em] text-ink-muted">actions</p>
          <div class="mt-6 grid gap-3">
            <.button :if={@event.phase == :lobby} phx-click="start_event">start event</.button>
            <.button :if={@event.phase == :battle} phx-click="start_voting">open crowd vote</.button>
            <.button :if={@event.phase == :voting} phx-click="simulate" variant="outline">
              simulate crowd votes
            </.button>
            <.button :if={@event.phase == :voting} phx-click="reveal">reveal result</.button>
            <.button :if={@event.phase == :revealed} phx-click="lock_result">
              lock and advance
            </.button>
            <.button
              :if={@event.phase in [:voting, :revealed]}
              phx-click="reset_votes"
              variant="quiet"
            >
              reset votes
            </.button>
            <.button phx-click="simulate_event" variant="outline">simulate whole event</.button>
            <.button phx-click="reset_event" variant="quiet">reset event</.button>
          </div>

          <div class="mt-10 border-t border-line pt-6">
            <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">theme</p>
            <div class="mt-4 space-y-4">
              <div class="flex gap-2">
                <.button
                  phx-click="set_theme"
                  phx-value-mode="system"
                  variant={if(@event.theme.mode == "system", do: "primary", else: "outline")}
                  size="sm"
                >
                  system
                </.button>
                <.button
                  phx-click="set_theme"
                  phx-value-mode="light"
                  variant={if(@event.theme.mode == "light", do: "primary", else: "outline")}
                  size="sm"
                >
                  light
                </.button>
                <.button
                  phx-click="set_theme"
                  phx-value-mode="dark"
                  variant={if(@event.theme.mode == "dark", do: "primary", else: "outline")}
                  size="sm"
                >
                  dark
                </.button>
              </div>
              <div class="flex flex-wrap gap-2">
                <button
                  :for={color <- @theme_colors}
                  type="button"
                  phx-click="set_theme"
                  phx-value-color={color.id}
                  class={[
                    "h-11 min-w-11 border px-3 text-[13px]",
                    @event.theme.color == color.id && "border-ink text-ink",
                    @event.theme.color != color.id && "border-line text-ink-muted"
                  ]}
                  aria-label={"accent #{color.label}"}
                >
                  <span
                    class="inline-block size-2 rounded-full align-middle"
                    style={"background: #{color.hex}"}
                  >
                  </span>
                  <span class="ml-2 align-middle">{color.label}</span>
                </button>
              </div>
            </div>
          </div>

          <div class="mt-10 border-t border-line pt-6">
            <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">public screens</p>
            <div class="mt-4 space-y-3 text-sm">
              <div class="flex items-center justify-between gap-4">
                <span class="text-ink-muted">stage</span><.link navigate={~p"/"} class="text-ink">/</.link>
              </div>
              <div class="flex items-center justify-between gap-4">
                <span class="text-ink-muted">audience</span><.link
                  navigate={~p"/vote"}
                  class="text-ink"
                >/vote</.link>
              </div>
              <div class="flex items-center justify-between gap-4">
                <span class="text-ink-muted">bracket</span><.link
                  navigate={~p"/bracket"}
                  class="text-ink"
                >/bracket</.link>
              </div>
              <div class="flex items-center justify-between gap-4">
                <span class="text-ink-muted">export</span><.link
                  href={~p"/export/event.json"}
                  class="text-ink"
                >json</.link>
              </div>
            </div>
          </div>
        </aside>
      </div>
    </Layouts.app>
    """
  end

  attr :label, :string, required: true
  attr :dancer, :map, required: true
  attr :votes, :integer, required: true
  attr :active, :boolean, default: false
  attr :color, :string, required: true

  def control_dancer(assigns) do
    ~H"""
    <div>
      <p class={[
        "text-[13px]",
        @color == "red" && "text-red-side",
        @color == "blue" && "text-blue-side"
      ]}>
        {@label}
      </p>
      <p class="mt-3 text-[32px] font-medium leading-none tracking-[-0.03em] text-ink">
        {@dancer.name}
      </p>
      <p class="mt-2 text-sm text-ink-muted">{@dancer.style} · {@dancer.city}</p>
      <p class="mt-4 text-[13px] text-ink-muted">
        <span class="tabular-nums text-ink">{@votes}</span> votes
      </p>
      <p
        :if={@active}
        class={[
          "mt-2 text-[13px]",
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

  defp track_value(nil), do: "waiting for dj"
  defp track_value(%{beat: nil}), do: "waiting for dj"
  defp track_value(%{beat: beat}), do: "#{beat.title} · #{beat.genre}"

  defp run_simulation do
    EventServer.reset_event()
    Process.sleep(250)
    EventServer.start_event()
    Process.sleep(250)

    Enum.each(1..200, fn _ ->
      state = EventServer.get_state()

      if state.phase != :finished do
        if state.phase == :lobby, do: EventServer.start_event()
        state = EventServer.get_state()

        if state.phase == :battle, do: EventServer.start_voting()
        Process.sleep(120)
        red = Enum.random(30..140)
        blue = Enum.random(30..140)
        blue = if blue == red, do: blue + 1, else: blue
        EventServer.simulate_votes(red, blue)
        Process.sleep(120)
        EventServer.reveal()
        Process.sleep(120)
        EventServer.lock_result()
        Process.sleep(120)
      end
    end)
  end
end
