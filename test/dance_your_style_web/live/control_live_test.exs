defmodule DanceYourStyleWeb.ControlLiveTest do
  use DanceYourStyleWeb.ConnCase, async: false

  import Phoenix.LiveViewTest

  alias DanceYourStyle.EventServer

  setup do
    EventServer.reset_event()
    :ok
  end

  test "control redirects without role", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/login?next=%2Fcontrol"}}} = live(conn, ~p"/control")
  end

  test "control advances phase and stage reflects it", %{conn: _conn} do
    control_conn =
      init_test_session(build_conn(), %{
        "role" => "control",
        "voter_id" => "c1",
        "display_name" => "op"
      })

    stage_conn =
      init_test_session(build_conn(), %{
        "role" => "stage",
        "voter_id" => "s1",
        "display_name" => "stage"
      })

    {:ok, control, _} = live(control_conn, ~p"/control")
    {:ok, stage, _} = live(stage_conn, ~p"/")

    control |> element("button", "start event") |> render_click()
    assert has_element?(stage, "span", "battle")
  end
end
