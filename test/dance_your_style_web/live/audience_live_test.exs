defmodule DanceYourStyleWeb.AudienceLiveTest do
  use DanceYourStyleWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias DanceYourStyle.EventServer

  setup do
    EventServer.reset_event()
    :ok
  end

  test "redirects to login without audience role", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/login?next=%2Fvote"}}} = live(conn, ~p"/vote")
  end

  test "audience can vote when voting is open", %{conn: conn} do
    conn =
      init_test_session(conn, %{
        "role" => "audience",
        "voter_id" => "voter-1",
        "display_name" => "sam"
      })

    EventServer.start_event()
    EventServer.start_voting()
    {:ok, view, _} = live(conn, ~p"/vote")

    view |> element("button[phx-value-side='red']") |> render_click()
    assert has_element?(view, "p", "vote received for red")
    assert has_element?(view, "p", "recorded as sam")
  end
end
