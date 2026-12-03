defmodule DanceYourStyleWeb.BracketLiveTest do
  use DanceYourStyleWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias DanceYourStyle.EventServer

  setup do
    EventServer.reset_event()
    :ok
  end

  test "renders bracket and battle detail", %{conn: conn} do
    conn =
      init_test_session(conn, %{"role" => "stage", "voter_id" => "v1", "display_name" => "op"})

    EventServer.start_event()
    EventServer.start_voting()
    EventServer.cast_vote("v1", :red, "sam")

    {:ok, view, _} = live(conn, ~p"/bracket")
    assert has_element?(view, "h1", "battle spider")

    {:ok, battle_view, _} = live(conn, ~p"/battles/round_of_16-1")
    assert has_element?(battle_view, "p", "transparent vote log")
    assert has_element?(battle_view, "span", "sam")
  end
end
