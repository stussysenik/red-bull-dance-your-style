defmodule DanceYourStyleWeb.Plugs.EnsureRole do
  @moduledoc false
  import Plug.Conn
  import Phoenix.Controller

  use Phoenix.VerifiedRoutes,
    endpoint: DanceYourStyleWeb.Endpoint,
    router: DanceYourStyleWeb.Router,
    statics: DanceYourStyleWeb.static_paths()

  def init(role), do: role

  def call(conn, role) do
    current = get_session(conn, :role)

    if current == to_string(role) or current == "admin" do
      conn
    else
      conn
      |> put_flash(:error, "sign in to access that view")
      |> redirect(to: ~p"/login?next=#{conn.request_path}")
      |> halt()
    end
  end
end
