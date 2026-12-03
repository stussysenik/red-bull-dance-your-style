defmodule DanceYourStyleWeb.CoreComponents do
  @moduledoc false
  use Phoenix.Component
  use Gettext, backend: DanceYourStyleWeb.Gettext

  alias Phoenix.LiveView.JS

  attr :id, :string, default: nil
  attr :flash, :map, default: %{}
  attr :title, :string, default: nil
  attr :kind, :atom, values: [:info, :error], doc: "used for styling and flash lookup"
  attr :rest, :global
  slot :inner_block

  def flash(assigns) do
    assigns = assign_new(assigns, :id, fn -> "flash-#{assigns.kind}" end)

    ~H"""
    <div
      :if={msg = render_slot(@inner_block) || Phoenix.Flash.get(@flash, @kind)}
      id={@id}
      phx-click={JS.push("lv:clear-flash", value: %{key: @kind}) |> hide("##{@id}")}
      role="alert"
      class={[
        "pointer-events-auto flex items-start gap-3 border px-4 py-3 text-sm",
        @kind == :info && "border-line bg-surface text-ink",
        @kind == :error && "border-line-strong bg-surface text-ink"
      ]}
      {@rest}
    >
      <.icon
        :if={@kind == :info}
        name="hero-information-circle"
        class="mt-0.5 size-4 shrink-0 text-ink-muted"
      />
      <.icon
        :if={@kind == :error}
        name="hero-exclamation-circle"
        class="mt-0.5 size-4 shrink-0 text-ink"
      />
      <div class="min-w-0 flex-1">
        <p :if={@title} class="font-medium">{@title}</p>
        <p class="text-ink-muted">{msg}</p>
      </div>
      <button
        type="button"
        class="text-ink-subtle transition hover:text-ink"
        aria-label={gettext("close")}
      >
        <.icon name="hero-x-mark" class="size-4" />
      </button>
    </div>
    """
  end

  attr :rest, :global,
    include: ~w(href navigate patch method download name value disabled type form)

  attr :class, :any, default: nil
  attr :variant, :string, values: ~w(primary outline quiet danger), default: "primary"
  attr :size, :string, values: ~w(sm md), default: "md"
  slot :inner_block, required: true

  def button(%{rest: rest} = assigns) do
    base =
      "inline-flex items-center justify-center gap-2 font-medium transition duration-150 ease-out select-none disabled:cursor-not-allowed disabled:opacity-35"

    size =
      case assigns[:size] do
        "sm" -> "h-11 min-h-11 px-4 text-[13px]"
        _ -> "h-11 min-h-11 px-5 text-sm"
      end

    variant =
      case assigns[:variant] do
        "outline" ->
          "border border-line-strong bg-transparent text-ink hover:bg-[rgb(0_0_0/0.04)] dark:hover:bg-[rgb(255_255_255/0.06)]"

        "quiet" ->
          "bg-transparent text-ink-muted hover:text-ink hover:bg-[rgb(0_0_0/0.04)] dark:hover:bg-[rgb(255_255_255/0.06)]"

        "danger" ->
          "border border-line-strong bg-transparent text-ink hover:bg-[rgb(0_0_0/0.04)] dark:hover:bg-[rgb(255_255_255/0.06)]"

        _ ->
          "bg-inverse text-on-inverse hover:opacity-90"
      end

    assigns = assign(assigns, :computed_class, [base, size, variant, assigns[:class]])

    if rest[:href] || rest[:navigate] || rest[:patch] do
      ~H"""
      <.link class={@computed_class} {@rest}>{render_slot(@inner_block)}</.link>
      """
    else
      ~H"""
      <button class={@computed_class} {@rest}>{render_slot(@inner_block)}</button>
      """
    end
  end

  attr :id, :any, default: nil
  attr :name, :any
  attr :label, :string, default: nil
  attr :value, :any

  attr :type, :string,
    default: "text",
    values: ~w(checkbox color date datetime-local email file month number password
               search select tel text textarea time url week hidden)

  attr :field, Phoenix.HTML.FormField
  attr :errors, :list, default: []
  attr :checked, :boolean
  attr :prompt, :string, default: nil
  attr :options, :list
  attr :multiple, :boolean, default: false
  attr :class, :any, default: nil
  attr :error_class, :any, default: nil

  attr :rest, :global,
    include: ~w(accept autocomplete capture cols disabled form list max maxlength min minlength
                multiple pattern placeholder readonly required rows size step)

  def input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(field: nil, id: assigns.id || field.id)
    |> assign(:errors, Enum.map(errors, &translate_error(&1)))
    |> assign_new(:name, fn -> if assigns.multiple, do: field.name <> "[]", else: field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> input()
  end

  def input(%{type: "hidden"} = assigns) do
    ~H"""
    <input type="hidden" id={@id} name={@name} value={@value} {@rest} />
    """
  end

  def input(%{type: "checkbox"} = assigns) do
    assigns =
      assign_new(assigns, :checked, fn ->
        Phoenix.HTML.Form.normalize_value("checkbox", assigns[:value])
      end)

    ~H"""
    <div class="mb-3">
      <label class="flex items-center gap-3 text-sm text-ink">
        <input
          type="hidden"
          name={@name}
          value="false"
          disabled={@rest[:disabled]}
          form={@rest[:form]}
        />
        <input
          type="checkbox"
          id={@id}
          name={@name}
          value="true"
          checked={@checked}
          class={@class || "size-4 border-line-strong bg-transparent text-ink"}
          {@rest}
        />
        <span>{@label}</span>
      </label>
      <.error :for={msg <- @errors}>{msg}</.error>
    </div>
    """
  end

  def input(%{type: "select"} = assigns) do
    ~H"""
    <div class="mb-4">
      <label class="block">
        <span :if={@label} class="mb-2 block text-[13px] text-ink-muted">{@label}</span>
        <select
          id={@id}
          name={@name}
          class={[
            @class || "h-11 w-full border border-line-strong bg-transparent px-3 text-sm text-ink",
            @errors != [] && (@error_class || "border-ink")
          ]}
          multiple={@multiple}
          {@rest}
        >
          <option :if={@prompt} value="">{@prompt}</option>
          {Phoenix.HTML.Form.options_for_select(@options, @value)}
        </select>
      </label>
      <.error :for={msg <- @errors}>{msg}</.error>
    </div>
    """
  end

  def input(%{type: "textarea"} = assigns) do
    ~H"""
    <div class="mb-4">
      <label class="block">
        <span :if={@label} class="mb-2 block text-[13px] text-ink-muted">{@label}</span>
        <textarea
          id={@id}
          name={@name}
          class={[
            @class ||
              "min-h-24 w-full border border-line-strong bg-transparent px-3 py-2 text-sm text-ink",
            @errors != [] && (@error_class || "border-ink")
          ]}
          {@rest}
        >{Phoenix.HTML.Form.normalize_value("textarea", @value)}</textarea>
      </label>
      <.error :for={msg <- @errors}>{msg}</.error>
    </div>
    """
  end

  def input(assigns) do
    ~H"""
    <div class="mb-4">
      <label class="block">
        <span :if={@label} class="mb-2 block text-[13px] text-ink-muted">{@label}</span>
        <input
          type={@type}
          name={@name}
          id={@id}
          value={Phoenix.HTML.Form.normalize_value(@type, @value)}
          class={[
            @class ||
              "h-11 w-full border border-line-strong bg-transparent px-3 text-sm text-ink placeholder:text-ink-subtle",
            @errors != [] && (@error_class || "border-ink")
          ]}
          {@rest}
        />
      </label>
      <.error :for={msg <- @errors}>{msg}</.error>
    </div>
    """
  end

  defp error(assigns) do
    ~H"""
    <p class="mt-2 flex items-center gap-2 text-[13px] text-ink-muted">
      <.icon name="hero-exclamation-circle" class="size-4" />
      {render_slot(@inner_block)}
    </p>
    """
  end

  slot :inner_block, required: true
  slot :subtitle
  slot :actions

  def header(assigns) do
    ~H"""
    <header class={[@actions != [] && "flex items-start justify-between gap-6", "mb-8"]}>
      <div>
        <h1 class="text-[28px] font-medium leading-[1.1] tracking-[-0.03em] text-ink sm:text-[40px]">
          {render_slot(@inner_block)}
        </h1>
        <p :if={@subtitle != []} class="mt-3 max-w-2xl text-[15px] leading-6 text-ink-muted">
          {render_slot(@subtitle)}
        </p>
      </div>
      <div :if={@actions != []} class="flex shrink-0 items-center gap-2">{render_slot(@actions)}</div>
    </header>
    """
  end

  attr :id, :string, required: true
  attr :rows, :list, required: true
  attr :row_id, :any, default: nil
  attr :row_click, :any, default: nil
  attr :row_item, :any, default: &Function.identity/1

  slot :col, required: true do
    attr :label, :string
  end

  slot :action

  def table(assigns) do
    assigns =
      with %{rows: %Phoenix.LiveView.LiveStream{}} <- assigns do
        assign(assigns, row_id: assigns.row_id || fn {id, _item} -> id end)
      end

    ~H"""
    <div class="overflow-x-auto border border-line">
      <table class="w-full text-left text-sm">
        <thead class="bg-surface text-ink-muted">
          <tr>
            <th :for={col <- @col} class="px-4 py-3 font-medium">{col[:label]}</th>
            <th :if={@action != []} class="px-4 py-3">
              <span class="sr-only">{gettext("actions")}</span>
            </th>
          </tr>
        </thead>
        <tbody id={@id} phx-update={is_struct(@rows, Phoenix.LiveView.LiveStream) && "stream"}>
          <tr :for={row <- @rows} id={@row_id && @row_id.(row)} class="border-t border-line">
            <td
              :for={col <- @col}
              phx-click={@row_click && @row_click.(row)}
              class={["px-4 py-3", @row_click && "hover:cursor-pointer"]}
            >
              {render_slot(col, @row_item.(row))}
            </td>
            <td :if={@action != []} class="px-4 py-3">
              <div class="flex gap-3">
                {for action <- @action, do: render_slot(action, @row_item.(row))}
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  slot :item, required: true do
    attr :title, :string, required: true
  end

  def list(assigns) do
    ~H"""
    <ul class="divide-y divide-line border-y border-line">
      <li :for={item <- @item} class="py-4">
        <div class="text-[13px] text-ink-muted">{item.title}</div>
        <div class="mt-1 text-sm text-ink">{render_slot(item)}</div>
      </li>
    </ul>
    """
  end

  attr :name, :string, required: true
  attr :class, :any, default: "size-4"

  def icon(%{name: "hero-" <> _} = assigns) do
    ~H"""
    <span class={[@name, @class]} />
    """
  end

  def show(js \\ %JS{}, selector) do
    JS.show(js,
      to: selector,
      time: 200,
      transition:
        {"transition-all ease-out duration-200", "opacity-0 translate-y-2",
         "opacity-100 translate-y-0"}
    )
  end

  def hide(js \\ %JS{}, selector) do
    JS.hide(js,
      to: selector,
      time: 150,
      transition:
        {"transition-all ease-in duration-150", "opacity-100 translate-y-0",
         "opacity-0 translate-y-2"}
    )
  end

  def translate_error({msg, opts}) do
    if count = opts[:count] do
      Gettext.dngettext(DanceYourStyleWeb.Gettext, "errors", msg, msg, count, opts)
    else
      Gettext.dgettext(DanceYourStyleWeb.Gettext, "errors", msg, opts)
    end
  end

  def translate_errors(errors, field) when is_list(errors) do
    for {^field, {msg, opts}} <- errors, do: translate_error({msg, opts})
  end
end
