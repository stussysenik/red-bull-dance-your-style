defmodule DanceYourStyle.EventServer do
  @moduledoc false
  use GenServer

  alias DanceYourStyle.Battle

  @name __MODULE__
  @topic "event:main"

  def start_link(_opts), do: GenServer.start_link(__MODULE__, Battle.new_event(), name: @name)

  def topic, do: @topic
  def get_state, do: GenServer.call(@name, :get)
  def export, do: GenServer.call(@name, :export)
  def start_event, do: GenServer.call(@name, :start_event)
  def start_voting, do: GenServer.call(@name, :start_voting)

  def cast_vote(voter_id, side, display_name \\ "guest"),
    do: GenServer.call(@name, {:cast_vote, voter_id, side, display_name})

  def vote(side), do: GenServer.call(@name, {:vote, side})
  def reveal, do: GenServer.call(@name, :reveal)
  def lock_result, do: GenServer.call(@name, :lock_result)
  def reset_votes, do: GenServer.call(@name, :reset_votes)
  def simulate_votes(red, blue), do: GenServer.call(@name, {:simulate, red, blue})
  def set_theme(attrs), do: GenServer.call(@name, {:set_theme, attrs})

  def create_event(participant_count),
    do: GenServer.call(@name, {:create_event, participant_count})

  def reset_event, do: GenServer.call(@name, :reset)

  @impl true
  def init(event), do: {:ok, Battle.normalize_event(event)}

  @impl true
  def handle_call(:get, _from, state), do: {:reply, state, state}
  def handle_call(:export, _from, state), do: {:reply, Battle.export(state), state}

  def handle_call(action, _from, state) do
    next = state |> Battle.normalize_event() |> then(&apply_action(action, &1))
    broadcast(next)
    {:reply, next, next}
  end

  defp apply_action(:start_event, state), do: Battle.start_event(state)
  defp apply_action(:start_voting, state), do: Battle.start_voting(state)

  defp apply_action({:cast_vote, voter_id, side, display_name}, state),
    do: Battle.cast_vote(state, voter_id, side, display_name)

  defp apply_action({:vote, side}, state), do: Battle.vote(state, side)
  defp apply_action(:reveal, state), do: Battle.reveal(state)
  defp apply_action(:lock_result, state), do: Battle.lock_result(state)
  defp apply_action(:reset_votes, state), do: Battle.reset_votes(state)
  defp apply_action({:simulate, red, blue}, state), do: Battle.simulate_votes(state, red, blue)
  defp apply_action({:set_theme, attrs}, state), do: Battle.set_theme(state, attrs)
  defp apply_action({:create_event, n}, _state), do: Battle.new_event(n)
  defp apply_action(:reset, state), do: Battle.new_event(Map.get(state, :participant_count, 16))

  defp broadcast(state) do
    Phoenix.PubSub.broadcast(DanceYourStyle.PubSub, @topic, {:event_updated, state})
  end
end
