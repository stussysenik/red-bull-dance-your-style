defmodule DanceYourStyleWeb.Layouts do
  @moduledoc false
  use DanceYourStyleWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  attr :current_scope, :map, default: nil
  attr :full_width, :boolean, default: false
  attr :event_theme, :map, default: nil
  attr :current_role, :string, default: nil
  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign_new(assigns, :event_theme, fn -> %{mode: "system", color: "ember"} end)
    assigns = assign(assigns, :event_theme, normalize_event_theme(assigns.event_theme))
    assigns = assign_new(assigns, :current_role, fn -> nil end)

    ~H"""
    <div
      id="app-shell"
      phx-hook="ThemeSync"
      data-mode={@event_theme.mode}
      data-color={@event_theme.color}
      class="min-h-screen bg-canvas text-ink"
    >
      <header class="border-b border-line">
        <div class="mx-auto flex h-14 max-w-[1120px] items-center justify-between px-6">
          <.link
            navigate={if @current_role, do: ~p"/", else: ~p"/login"}
            class="flex items-center gap-3 text-[13px] font-medium tracking-[0.08em] text-ink-muted"
          >
            <span class="inline-block h-2 w-2 rounded-full bg-accent" aria-hidden="true"></span>
            <span>red bull dance your style</span>
          </.link>
          <nav class="flex items-center gap-2">
            <.link
              :if={@current_role in ["stage", "admin"]}
              navigate={~p"/"}
              class="px-3 py-2 text-[13px] text-ink-muted transition hover:text-ink"
            >
              stage
            </.link>
            <.link
              :if={@current_role in ["stage", "admin"]}
              navigate={~p"/bracket"}
              class="px-3 py-2 text-[13px] text-ink-muted transition hover:text-ink"
            >
              bracket
            </.link>
            <.link
              :if={@current_role in ["audience", "admin"]}
              navigate={~p"/vote"}
              class="px-3 py-2 text-[13px] text-ink-muted transition hover:text-ink"
            >
              vote
            </.link>
            <.link
              :if={@current_role in ["control", "admin"]}
              navigate={~p"/control"}
              class="px-3 py-2 text-[13px] text-ink-muted transition hover:text-ink"
            >
              control
            </.link>
            <.form :if={@current_role} for={%{}} action={~p"/session"} method="delete" class="inline">
              <button
                type="submit"
                class="px-3 py-2 text-[13px] text-ink-muted transition hover:text-ink"
              >
                sign out
              </button>
            </.form>
            <.link
              :if={!@current_role}
              navigate={~p"/login"}
              class="px-3 py-2 text-[13px] text-ink-muted transition hover:text-ink"
            >
              sign in
            </.link>
          </nav>
        </div>
      </header>
      <main class={[@full_width && "px-0 py-0", !@full_width && "px-6 py-10 sm:py-12"]}>
        <div class={[@full_width && "w-full", !@full_width && "mx-auto max-w-[1120px]"]}>
          {render_slot(@inner_block)}
        </div>
      </main>
    </div>
    <.flash_group flash={@flash} />
    """
  end

  attr :flash, :map, required: true
  attr :id, :string, default: "flash-group"

  def flash_group(assigns) do
    ~H"""
    <div
      id={@id}
      aria-live="polite"
      class="fixed right-4 top-4 z-50 flex w-80 max-w-[calc(100vw-2rem)] flex-col gap-2"
    >
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />
      <.flash
        id="client-error"
        kind={:error}
        title={gettext("connection lost")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
      <.flash
        id="server-error"
        kind={:error}
        title={gettext("something went wrong")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  defp normalize_event_theme(%{mode: mode, color: color}),
    do: %{mode: mode || "system", color: color || "ember"}

  defp normalize_event_theme(%{"mode" => mode, "color" => color}),
    do: %{mode: mode || "system", color: color || "ember"}

  defp normalize_event_theme(_), do: %{mode: "system", color: "ember"}
end
