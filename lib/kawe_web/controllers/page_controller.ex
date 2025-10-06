defmodule KaweWeb.PageController do
  use KaweWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
