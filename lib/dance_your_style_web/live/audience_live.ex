defmodule DanceYourStyleWeb.AudienceLive do
  use DanceYourStyleWeb, :live_view

  alias DanceYourStyle.{Battle, EventServer}

  @impl true
  def mount(_params, session, socket) do
    if connected?(socket),
      do: Phoenix.PubSub.subscribe(DanceYourStyle.PubSub, EventServer.topic())

    event = EventServer.get_state()
    voter_id = session["voter_id"]
    display_name = session["display_name"] || "guest"
    voted = Battle.voter_choice(event, voter_id)
    voted = if voted, do: Atom.to_string(voted), else: nil

    {:ok,
     socket
     |> assign(:event, event)
     |> assign(:voter_id, voter_id)
     |> assign(:display_name, display_name)
     |> assign(:voted, voted)
     |> assign(:current_role, session["role"])
     |> assign(:page_title, "vote")}
  end

  @impl true
  def handle_info({:event_updated, event}, socket) do
    voted = Battle.voter_choice(event, socket.assigns.voter_id)
    voted = if voted, do: Atom.to_string(voted), else: nil
    {:noreply, assign(socket, event: event, voted: voted)}
  end

  @impl true
  def handle_event("vote", %{"side" => side}, socket) when side in ["red", "blue"] do
    EventServer.cast_vote(
      socket.assigns.voter_id,
      String.to_existing_atom(side),
      socket.assigns.display_name
    )

    {:noreply, assign(socket, :voted, side)}
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :match, Battle.current_match(assigns.event))

    ~H"""
    <Layouts.app flash={@flash} event_theme={@event.theme} current_role={@current_role}>
      <div class="mx-auto max-w-[560px] py-4 sm:py-10">
        <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">audience vote</p>
        <h1 class="mt-4 text-[40px] font-medium leading-[0.95] tracking-[-0.045em] text-ink sm:text-[56px]">
          choose your winner
        </h1>
        <p class="mt-4 text-[15px] leading-7 text-ink-muted">
          signed in as {@display_name}. vote on rhythm, movement, creativity, and charisma.
        </p>

        <div class="mt-10 border-y border-line py-5">
          <div class="flex items-center justify-between gap-4 text-[13px] text-ink-muted">
            <span>{Battle.round_label(@event.round)}</span>
            <span>{Battle.phase_label(@event.phase)}</span>
          </div>
        </div>

        <%= if @match && @event.phase != :finished do %>
          <div class="mt-8 grid gap-4">
            <.vote_button
              side="red"
              label={@match.red.name}
              detail={"#{@match.red.style} · #{@match.red.city}"}
              disabled={@event.phase != :voting or @voted != nil}
              selected={@voted == "red"}
              winner={@event.phase == :revealed and @match.winner_id == @match.red.id}
            />
            <.vote_button
              side="blue"
              label={@match.blue.name}
              detail={"#{@match.blue.style} · #{@match.blue.city}"}
              disabled={@event.phase != :voting or @voted != nil}
              selected={@voted == "blue"}
              winner={@event.phase == :revealed and @match.winner_id == @match.blue.id}
            />
          </div>

          <div class="mt-8 border-t border-line pt-6 text-[15px] text-ink-muted" aria-live="polite">
            <p :if={@event.phase == :lobby}>voting opens when the battle starts.</p>
            <p :if={@event.phase == :battle}>watch the floor. voting opens after the round.</p>
            <p :if={@event.phase == :voting and @voted == nil}>tap a dancer to cast your vote.</p>
            <p :if={@event.phase == :voting and @voted != nil}>
              vote received for {@voted}. recorded as {@display_name}.
            </p>
            <p :if={@event.phase == :revealed}>
              crowd result is in.
              <.link
                :if={@match}
                navigate={~p"/battles/#{@match.id}"}
                class="underline underline-offset-4 text-ink"
              >
                view battle detail
              </.link>
            </p>
          </div>
        <% else %>
          <div class="mt-10 border-t border-line pt-8">
            <p class="text-[13px] text-ink-muted">winner</p>
            <p class="mt-3 text-[48px] font-medium leading-none tracking-[-0.04em] text-ink">
              {@event.winner && @event.winner.name}
            </p>
          </div>
        <% end %>
      </div>
    </Layouts.app>
    """
  end

  attr :side, :string, required: true
  attr :label, :string, required: true
  attr :detail, :string, required: true
  attr :disabled, :boolean, default: false
  attr :selected, :boolean, default: false
  attr :winner, :boolean, default: false

  def vote_button(assigns) do
    ~H"""
    <button
      type="button"
      phx-click="vote"
      phx-value-side={@side}
      disabled={@disabled}
      class={[
        "flex min-h-[88px] w-full items-center justify-between gap-4 border px-5 py-4 text-left transition duration-150 ease-out",
        @selected && @side == "red" && "border-red-side bg-red-side text-white",
        @selected && @side == "blue" && "border-blue-side bg-blue-side text-white",
        @winner && !@selected && @side == "red" && "border-red-side bg-surface text-red-side",
        @winner && !@selected && @side == "blue" && "border-blue-side bg-surface text-blue-side",
        !@selected && !@winner && "border-line bg-surface text-ink hover:border-line-strong",
        @disabled && !@selected && !@winner && "opacity-45 hover:border-line"
      ]}
    >
      <div>
        <p class={[
          "text-[13px] tracking-[0.08em]",
          @selected && "text-white/80",
          !@selected && @side == "red" && "text-red-side",
          !@selected && @side == "blue" && "text-blue-side"
        ]}>
          {@side}
        </p>
        <p class="mt-2 text-[28px] font-medium leading-none tracking-[-0.03em]">{@label}</p>
        <p class={["mt-2 text-sm", @selected && "text-white/80", !@selected && "text-ink-muted"]}>
          {@detail}
        </p>
      </div>
      <div class={["text-[13px]", @selected && "text-white/80", !@selected && "text-ink-muted"]}>
        <%= cond do %>
          <% @selected -> %>
            selected
          <% @winner -> %>
            winner
          <% @disabled -> %>
            locked
          <% true -> %>
            vote
        <% end %>
      </div>
    </button>
    """
  end
end
