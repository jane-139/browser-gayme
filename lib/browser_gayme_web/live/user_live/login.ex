defmodule BrowserGaymeWeb.UserLive.Login do
  use BrowserGaymeWeb, :live_view

  alias BrowserGayme.Accounts

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
    <div id="home">
      <div class="home">home stuff goes here</div>
      <div class="login-form">
        <div>
          <.header>
            <p>Log in</p>
            <!--<:subtitle>
              <%= if @current_scope do %>
                You need to reauthenticate to perform sensitive actions on your account.
              <% else %>
                Don't have an account? <.link
                  navigate={~p"/users/register"}
                  phx-no-format
                >Sign up</.link> for an account now.
              <% end %>
            </:subtitle>-->
          </.header>
        </div>
        <!--
        <div :if={local_mail_adapter?()} class="alert alert-info">
          <div>
            <p>You are running in debug mode. Emails will not actually be sent.</p>
            <p>
              To see any emails that would have been sent, visit <.link
                href="/dev/mailbox"
                class="underline"
              >the mailbox page</.link>.
            </p>
          </div>
        </div>
        -->

        <.form
          :let={f}
          for={@form}
          id="login_form_password"
          action={~p"/users/log-in"}
          phx-submit="submit_password"
          phx-trigger-action={@trigger_submit}
        >
          <.input
            class="form-input"
            readonly={!!@current_scope}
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
          <.button class="button" name={@form[:remember_me].name} value="true">
            Log in
          </.button>

          <label>
          <input type="checkbox"/>
          Remember Me
          </label>

        </.form>

        <div id="login-seperator">or log in with</div>

        <.form
          :let={f}
          for={@form}
          id="login_form_magic"
          action={~p"/users/log-in"}
          phx-submit="submit_magic"
        >
          <.input
            class="form-input"
            readonly={!!@current_scope}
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

        <p>No account? Register here</p>
      </div>
    </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    email =
      Phoenix.Flash.get(socket.assigns.flash, :email) ||
        get_in(socket.assigns, [:current_scope, Access.key(:user), Access.key(:email)])

    form = to_form(%{"email" => email}, as: "user")

    {:ok, assign(socket, form: form, trigger_submit: false)}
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
      "If your email is in our system, you will receive instructions for logging in shortly."

    {:noreply,
     socket
     |> put_flash(:info, info)
     |> push_navigate(to: ~p"/users/log-in")}
  end

  defp local_mail_adapter? do
    Application.get_env(:browser_gayme, BrowserGayme.Mailer)[:adapter] == Swoosh.Adapters.Local
  end
end
