defmodule VcUiWeb.PageController do
  use VcUiWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
