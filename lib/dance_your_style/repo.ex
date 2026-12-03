defmodule DanceYourStyle.Repo do
  use Ecto.Repo,
    otp_app: :dance_your_style,
    adapter: Ecto.Adapters.SQLite3
end
