defmodule DanceYourStyleWeb.SessionController do
  use DanceYourStyleWeb, :controller

  @roles ~w(audience control stage admin)

  def create(conn, %{"role" => role, "name" => name} = params) when role in @roles do
    voter_id = get_session(conn, :voter_id) || Ecto.UUID.generate()
    display_name = name |> to_string() |> String.trim() |> String.slice(0, 24)
    display_name = if display_name == "", do: default_name(role), else: display_name
    next = params["next"] |> safe_next() |> default_next_for_role(role)

    conn
    |> put_session(:role, role)
    |> put_session(:voter_id, voter_id)
    |> put_session(:display_name, display_name)
    |> put_flash(:info, "signed in as #{display_name}")
    |> redirect(to: next)
  end

  def create(conn, params) do
    next = safe_next(params["next"]) || "/"

    conn
    |> put_flash(:error, "choose a role to continue")
    |> redirect(to: ~p"/login?next=#{next}")
  end

  def delete(conn, _params) do
    conn
    |> configure_session(drop: true)
    |> put_flash(:info, "signed out")
    |> redirect(to: ~p"/login")
  end

  defp safe_next("/" <> _ = path), do: path
  defp safe_next(_), do: nil

  defp default_next_for_role(nil, "audience"), do: ~p"/vote"
  defp default_next_for_role(nil, "stage"), do: ~p"/"
  defp default_next_for_role(nil, "control"), do: ~p"/control"

  defp default_next_for_role(path, "audience"),
    do: if(String.starts_with?(path, "/vote"), do: path, else: ~p"/vote")

  defp default_next_for_role(path, "stage"),
    do:
      if(
        path in ["/", "/bracket"] or String.starts_with?(path, "/battles/") or
          String.starts_with?(path, "/export/"),
        do: path,
        else: ~p"/"
      )

  defp default_next_for_role(path, "control"),
    do: if(String.starts_with?(path, "/control"), do: path, else: ~p"/control")

  defp default_next_for_role(nil, "admin"), do: ~p"/control"
  defp default_next_for_role(path, "admin"), do: path

  defp default_next_for_role(_path, _role), do: ~p"/"

  defp default_name("control"), do: "operator"
  defp default_name("stage"), do: "stage"
  defp default_name("admin"), do: "admin"
  defp default_name(_), do: "guest"
end
