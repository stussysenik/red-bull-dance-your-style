defmodule DanceYourStyleWeb.ExportController do
  use DanceYourStyleWeb, :controller

  alias DanceYourStyle.EventServer

  def event(conn, _params) do
    data = EventServer.export()

    conn
    |> put_resp_content_type("application/json")
    |> put_resp_header(
      "content-disposition",
      "attachment; filename=\"dance-your-style-event.json\""
    )
    |> send_resp(200, Jason.encode!(data, pretty: true))
  end
end
