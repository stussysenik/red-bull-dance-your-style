defmodule DanceYourStyleWeb.Router do
  use DanceYourStyleWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {DanceYourStyleWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :require_audience do
    plug DanceYourStyleWeb.Plugs.EnsureRole, :audience
  end

  pipeline :require_stage do
    plug DanceYourStyleWeb.Plugs.EnsureRole, :stage
  end

  pipeline :require_control do
    plug DanceYourStyleWeb.Plugs.EnsureRole, :control
  end

  scope "/", DanceYourStyleWeb do
    pipe_through :browser

    live "/login", LoginLive, :index
    post "/session", SessionController, :create
    delete "/session", SessionController, :delete
  end

  scope "/", DanceYourStyleWeb do
    pipe_through [:browser, :require_stage]

    live "/", StageLive, :index
    live "/bracket", BracketLive, :index
    get "/export/event.json", ExportController, :event
  end

  scope "/", DanceYourStyleWeb do
    pipe_through [:browser, :require_audience]

    live "/vote", AudienceLive, :index
  end

  pipeline :require_any_role do
    plug DanceYourStyleWeb.Plugs.EnsureRole, ["audience", "stage", "control"]
  end

  scope "/", DanceYourStyleWeb do
    pipe_through [:browser, :require_any_role]

    live "/battles/:id", BattleLive, :show
  end

  scope "/", DanceYourStyleWeb do
    pipe_through [:browser, :require_control]

    live "/control", ControlLive, :index
  end

  if Application.compile_env(:dance_your_style, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: DanceYourStyleWeb.Telemetry
    end
  end
end
