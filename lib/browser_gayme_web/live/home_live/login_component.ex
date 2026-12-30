defmodule BrowserGaymeWeb.HomeLive.LoginComponent do
  use BrowserGaymeWeb, :live_component

  alias BrowserGayme.Accounts

  @impl true
  def mount(socket) do
    {:ok, assign(socket, form: to_form(%{}, as: "user"), trigger_submit: false)}
  end

  @impl true
  def update(%{email: email}, socket) do
    form = to_form(%{email: email}, as: "user")
    {:ok, assign(socket, form: form)}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}
  
  @impl true
  def render(assigns) do
    ~H"""
    <div class="login-form">
        <div>
            <h1>Login</h1>
        </div>
        <.form
            :let={f}
            for={@form}
            id="login_form_password"
            method="post"
            action={~p"/users/log-in"}
            phx-submit="submit_password"
            phx-trigger-action={@trigger_submit}
            phx-target={@myself}
        >
            <.input
                class="form-input"
                field={f[:email]}
                type="email"
                label="Email"
                autocomplete="username"
                spellcheck="false"
                required
            />
            <.input
                class="form-input"
                field={@form[:password]}
                type="password"
                label="Password"
                autocomplete="current-password"
                spellcheck="false"
            />
            <.button class="button">
                Log in
            </.button>
            <label>
                <input name={@form[:remember_me].name} type="checkbox" checked/>
                Remember Me
            </label>

        </.form>

        <div id="login-seperator">or log in with</div>

        <.form
            :let={f}
            for={@form}
            id="login_form_magic"
            phx-submit="submit_magic"
            phx-target={@myself}
        >
            <.input
                class="form-input"
                field={f[:email]}
                type="email"
                label="Email"
                autocomplete="username"
                spellcheck="false"
                required
                phx-mounted={JS.focus()}
            />
            <.button class="button">
                Send Link
            </.button>
        </.form>

        <a href={~p"/users/register"}>Need an account?</a>
    </div>
    """
  end

  @impl true
  def handle_event("submit_password", _params, socket) do
    {:noreply, assign(socket, :trigger_submit, true)}
  end

  def handle_event("submit_magic", %{"user" => %{"email" => email}}, socket) do
    if user = Accounts.get_user_by_email(email) do
      Accounts.deliver_login_instructions(
        user,
        &url(~p"/users/log-in/#{&1}")
      )
    end

    info =
      "Check your email, nerd :3"

    {:noreply,
     socket
     |> put_flash(:info, info)
     |> push_navigate(to: ~p"/")}
  end
end
