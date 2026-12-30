defmodule BrowserGaymeWeb.HomeLive do
  use BrowserGaymeWeb, :live_view

  alias BrowserGaymeWeb.HomeLive.LoginComponent
  
  def mount(_params, _session, socket) do
    socket =
      if socket.assigns.current_scope do
        IO.inspect("navigate")
        push_navigate(socket, to: ~p"/play")
      else
        socket
      end
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div id="home">
        <div class="home">This is the testing homepage. It exists because we need somewhere that is accessible before the user is logged in. Eventually there will be some info here but pshhhhh that's for later. Once you create an account and login, a play button will appear in the navbar, which will bring you to the map.</div>
            <%= if is_nil(@current_scope) do %>
                <.live_component
                    module={LoginComponent}
                    id="login"/>
            <% end %>
      </div>
    </Layouts.app>
    """
  end
end
