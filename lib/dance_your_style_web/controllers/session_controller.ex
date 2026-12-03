defmodule DanceYourStyleWeb.SessionController do
  use DanceYourStyleWeb, :controller

  @roles ~w(audience control stage)

  def create(conn, %{"role" => role, "name" => name} = params) when role in @roles do
    voter_id = get_session(conn, :voter_id) || Ecto.UUID.generate()
    next = safe_next(params["next"])
    display_name = name |> to_string() |> String.trim() |> String.slice(0, 24)
    display_name = if display_name == "", do: default_name(role), else: display_name

    conn
    |> put_session(:role, role)
    |> put_session(:voter_id, voter_id)
    |> put_session(:display_name, display_name)
    |> put_flash(:info, "signed in as #{display_name}")
    |> redirect(to: next)
  end

  def create(conn, params) do
    conn
    |> put_flash(:error, "choose a role to continue")
    |> redirect(to: ~p"/login?next=#{safe_next(params["next"])}")
  end

  def delete(conn, _params) do
    conn
    |> configure_session(drop: true)
    |> put_flash(:info, "signed out")
    |> redirect(to: ~p"/login")
  end

  defp safe_next("/" <> _ = path), do: path
  defp safe_next(_), do: ~p"/"

  defp default_name("control"), do: "operator"
  defp default_name("stage"), do: "stage"
  defp default_name(_), do: "guest"
end
