defmodule DanceYourStyleWeb.ErrorJSONTest do
  use DanceYourStyleWeb.ConnCase, async: true

  test "renders 404" do
    assert DanceYourStyleWeb.ErrorJSON.render("404.json", %{}) == %{
             errors: %{detail: "Not Found"}
           }
  end

  test "renders 500" do
    assert DanceYourStyleWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
