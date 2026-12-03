defmodule DanceYourStyleWeb.LoginLive do
  use DanceYourStyleWeb, :live_view

  @impl true
  def mount(params, session, socket) do
    signed_in? = is_binary(session["role"])
    next = params["next"] || "/"
    role = session["role"] || role_from_next(next)

    {:ok,
     socket
     |> assign(:page_title, "sign in")
     |> assign(:next, next)
     |> assign(:current_role, role)
     |> assign(:signed_in?, signed_in?)
     |> assign(:display_name, session["display_name"] || "")}
  end

  defp role_from_next("/vote" <> _), do: "audience"
  defp role_from_next("/control" <> _), do: "control"
  defp role_from_next("/bracket" <> _), do: "stage"
  defp role_from_next("/battles/" <> _), do: "stage"
  defp role_from_next("/export/" <> _), do: "stage"
  defp role_from_next(_), do: "audience"

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="mx-auto max-w-[560px] py-4 sm:py-10">
        <p class="text-[13px] font-medium tracking-[0.08em] text-ink-muted">access</p>
        <h1 class="mt-4 text-[40px] font-medium leading-[0.95] tracking-[-0.045em] text-ink sm:text-[56px]">
          sign in
        </h1>
        <p class="mt-4 max-w-xl text-[15px] leading-7 text-ink-muted">
          choose a device role. stage shows the battle, audience votes, control runs the event, admin gets all access.
        </p>

        <div
          :if={@signed_in?}
          class="mt-6 border border-line bg-surface px-4 py-3 text-sm text-ink-muted"
        >
          signed in as <span class="text-ink">{@display_name}</span>
          ({@current_role}). you can continue or sign out below.
        </div>

        <form action={~p"/session"} method="post" class="mt-10 space-y-8">
          <input type="hidden" name="_csrf_token" value={Plug.CSRFProtection.get_csrf_token()} />
          <input type="hidden" name="next" value={@next} />

          <div>
            <label for="display-name" class="mb-2 block text-[13px] text-ink-muted">
              display name
            </label>
            <input
              id="display-name"
              name="name"
              value={@display_name}
              placeholder="your name"
              class="h-11 w-full border border-line-strong bg-transparent px-3 text-sm text-ink placeholder:text-ink-subtle"
              maxlength="24"
            />
          </div>

          <fieldset class="space-y-3">
            <legend class="mb-2 block text-[13px] text-ink-muted">role</legend>
            <label class="flex min-h-11 cursor-pointer items-center justify-between border border-line px-4 py-3">
              <span>
                <span class="block text-sm text-ink">audience</span><span class="block text-[13px] text-ink-muted">vote on your device</span>
              </span>
              <input
                type="radio"
                name="role"
                value="audience"
                checked={@current_role in [nil, "audience"]}
                class="size-4"
              />
            </label>
            <label class="flex min-h-11 cursor-pointer items-center justify-between border border-line px-4 py-3">
              <span>
                <span class="block text-sm text-ink">stage</span><span class="block text-[13px] text-ink-muted">central board view</span>
              </span>
              <input
                type="radio"
                name="role"
                value="stage"
                checked={@current_role == "stage"}
                class="size-4"
              />
            </label>
            <label class="flex min-h-11 cursor-pointer items-center justify-between border border-line px-4 py-3">
              <span>
                <span class="block text-sm text-ink">control</span><span class="block text-[13px] text-ink-muted">run the event</span>
              </span>
              <input
                type="radio"
                name="role"
                value="control"
                checked={@current_role == "control"}
                class="size-4"
              />
            </label>
            <label class="flex min-h-11 cursor-pointer items-center justify-between border border-line px-4 py-3">
              <span>
                <span class="block text-sm text-ink">admin</span><span class="block text-[13px] text-ink-muted">all views and controls</span>
              </span>
              <input
                type="radio"
                name="role"
                value="admin"
                checked={@current_role == "admin"}
                class="size-4"
              />
            </label>
          </fieldset>

          <div class="flex items-center gap-3">
            <.button type="submit">continue</.button>
            <.form :if={@signed_in?} for={%{}} action={~p"/session"} method="delete" class="inline">
              <button type="submit" class="text-sm text-ink-muted hover:text-ink">sign out</button>
            </.form>
          </div>
        </form>
      </div>
    </Layouts.app>
    """
  end
end
