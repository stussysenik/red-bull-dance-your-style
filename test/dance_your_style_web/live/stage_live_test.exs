defmodule DanceYourStyleWeb.StageLiveTest do
  use DanceYourStyleWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias DanceYourStyle.EventServer

  setup do
    EventServer.reset_event()
    :ok
  end

  test "redirects to login without stage role", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/login?next=%2F"}}} = live(conn, ~p"/")
  end

  test "renders stage for signed in stage role", %{conn: conn} do
    conn =
      init_test_session(conn, %{"role" => "stage", "voter_id" => "v1", "display_name" => "op"})

    {:ok, view, _html} = live(conn, ~p"/")
    assert has_element?(view, "#stage-title", "red bull dance your style")
    assert has_element?(view, "p", "crowd vote")
  end
end
