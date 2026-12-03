defmodule DanceYourStyleWeb.SessionControllerTest do
  use DanceYourStyleWeb.ConnCase, async: true

  test "audience login defaults to vote path and keeps voter id", %{conn: conn} do
    conn = post(conn, ~p"/session", %{"role" => "audience", "name" => "sam", "next" => "/"})
    assert redirected_to(conn) == "/vote"
    assert get_session(conn, :role) == "audience"
    assert get_session(conn, :voter_id)
    assert get_session(conn, :display_name) == "sam"

    conn =
      recycle(conn)
      |> post(~p"/session", %{"role" => "audience", "name" => "sam2", "next" => "/vote"})

    assert redirected_to(conn) == "/vote"
    assert get_session(conn, :display_name) == "sam2"
  end

  test "stage role cannot be redirected into control", %{conn: conn} do
    conn = post(conn, ~p"/session", %{"role" => "stage", "name" => "op", "next" => "/control"})
    assert redirected_to(conn) == "/"
  end
end
