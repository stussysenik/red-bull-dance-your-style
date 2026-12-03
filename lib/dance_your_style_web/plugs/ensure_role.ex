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
    roles = List.wrap(role) |> Enum.map(&to_string/1)

    if role_allowed?(current, roles) do
      conn
    else
      conn
      |> put_flash(:error, "sign in to access that view")
      |> redirect(to: ~p"/login?next=#{conn.request_path}")
      |> halt()
    end
  end

  defp role_allowed?("admin", _roles), do: true
  defp role_allowed?(current, roles), do: current in roles
end
