defmodule DanceYourStyleWeb.BattleLive do
  use DanceYourStyleWeb, :live_view

  alias DanceYourStyle.{Battle, EventServer}

  @impl true
  def mount(%{"id" => id}, session, socket) do
    if connected?(socket),
      do: Phoenix.PubSub.subscribe(DanceYourStyle.PubSub, EventServer.topic())

    event = EventServer.get_state()

    {:ok,
     socket
     |> assign(:event, event)
     |> assign(:display_name, session["display_name"])
     |> assign(:battle_id, id)
     |> assign(:current_role, session["role"])
     |> assign(:page_title, "battle")}
  end

  @impl true
  def handle_info({:event_updated, event}, socket), do: {:noreply, assign(socket, :event, event)}

  @impl true
  def render(assigns) do
    match = Enum.find(assigns.event.bracket, &(&1.id == assigns.battle_id))
    votes = if match, do: Battle.votes_for_match(assigns.event, match.id), else: []
    assigns = assign(assigns, match: match, votes: votes)

    ~H"""
    <Layouts.app flash={@flash} event_theme={@event.theme} current_role={@current_role}>
      <%= if @match do %>
        <div class="flex items-end justify-between gap-6">
          <div>
            <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">battle detail</p>
            <h1 class="mt-4 text-[40px] font-medium leading-[0.95] tracking-[-0.045em] text-ink sm:text-[56px]">
              {@match.red.name} vs {@match.blue.name}
            </h1>
            <p class="mt-4 text-[15px] leading-7 text-ink-muted">
              battle {@match.order} · {Battle.round_label(@match.round)} · {@match.status} · {track_value(
                @match
              )}
            </p>
          </div>
          <.link
            navigate={~p"/bracket"}
            class="text-sm text-ink-muted underline underline-offset-4 hover:text-ink"
          >
            back to bracket
          </.link>
        </div>

        <div class="mt-10 grid gap-8 border-y border-line py-8 sm:grid-cols-2">
          <.score_card
            side="red"
            dancer={@match.red}
            votes={@match.red_votes}
            winner={@match.winner_id == @match.red.id}
          />
          <.score_card
            side="blue"
            dancer={@match.blue}
            votes={@match.blue_votes}
            winner={@match.winner_id == @match.blue.id}
          />
        </div>

        <div class="mt-10">
          <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">transparent vote log</p>
          <div class="mt-4 border border-line">
            <div :if={@votes == []} class="px-4 py-6 text-sm text-ink-muted">
              <%= if bye_match?(@match) do %>
                bye — no votes.
              <% else %>
                no individual votes recorded for this battle. simulated totals may not include voter identities.
              <% end %>
            </div>
            <ul :if={@votes != []} class="divide-y divide-line">
              <li
                :for={vote <- @votes}
                class="flex items-center justify-between gap-4 px-4 py-3 text-sm"
              >
                <span class="text-ink">{vote.name}</span>
                <span class={[
                  "text-[13px] tracking-[0.04em]",
                  vote.side == :red && "text-red-side",
                  vote.side == :blue && "text-blue-side"
                ]}>
                  voted {vote.side}
                </span>
              </li>
            </ul>
          </div>
        </div>
      <% else %>
        <p class="text-sm text-ink-muted">battle not found.</p>
        <.link
          navigate={~p"/bracket"}
          class="mt-4 inline-block text-sm text-ink underline underline-offset-4"
        >
          back to bracket
        </.link>
      <% end %>
    </Layouts.app>
    """
  end

  attr :side, :string, required: true
  attr :dancer, :map, required: true
  attr :votes, :integer, required: true
  attr :winner, :boolean, required: true

  def score_card(assigns) do
    ~H"""
    <div>
      <p class={[
        "text-[13px]",
        @side == "red" && "text-red-side",
        @side == "blue" && "text-blue-side"
      ]}>
        {@side}
      </p>
      <p class="mt-3 text-[40px] font-medium leading-none tracking-[-0.04em] text-ink">
        {@dancer.name}
      </p>
      <p class="mt-3 text-sm text-ink-muted">{@dancer.style} · {@dancer.city}</p>
      <p class="mt-4 text-sm text-ink-muted">
        <span class="tabular-nums text-ink">{@votes}</span> votes
      </p>
      <p
        :if={@winner}
        class={[
          "mt-2 text-[13px]",
          @side == "red" && "text-red-side",
          @side == "blue" && "text-blue-side"
        ]}
      >
        crowd winner
      </p>
    </div>
    """
  end

  defp track_value(%{beat: nil}), do: "waiting for dj"
  defp track_value(%{beat: beat}), do: "#{beat.title} · #{beat.genre}"
  defp bye_match?(%{red: %{id: "bye"}}), do: true
  defp bye_match?(%{blue: %{id: "bye"}}), do: true
  defp bye_match?(_), do: false
end
