defmodule BrowserGaymeWeb.MainLive.ItemsComponent do
  use Phoenix.Component

  def items(assigns) do
    ~H"""
    <div class="panel panel-connect-right room-contents"></div>
    """
  end
end
