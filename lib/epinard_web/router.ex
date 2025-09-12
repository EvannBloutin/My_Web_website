defmodule EpinardWeb.Router do
  @moduledoc """
  The Router module defines the routes and pipelines for the Epinard web application.
  It sets up different scopes for authentication, admin functionalities, and general user access,
  applying appropriate plugs and layouts for each section.
  """
  use EpinardWeb, :router

  import EpinardWeb.UserAuth

  @content_security_policy (case Mix.env() do
                              :prod ->
                                "default-src 'self'; img-src 'self' data: https:; script-src 'self'; style-src 'self' 'unsafe-inline'"

                              _env ->
                                "default-src 'self' 'unsafe-eval'; connect-src 'self' ws://localhost:4000; script-src 'self' 'unsafe-eval' http://localhost:4007; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:;"
                            end)

  pipeline :browser do
    plug :put_secure_browser_headers, %{
      "content-security-policy" => @content_security_policy
    }

    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {EpinardWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :oauth do
    plug :put_secure_browser_headers, %{
      "content-security-policy" => @content_security_policy
    }

    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_flash
    plug :put_root_layout, {EpinardWeb.Layouts, :root}
    plug :put_secure_browser_headers
    plug :protect_from_forgery
    plug Ueberauth
  end

  ## Authentication Routes

  scope "/", EpinardWeb do
    pipe_through [:browser, :redirect_if_user_is_authenticated]

    live_session :redirect_if_user_is_authenticated,
      on_mount: [
        {EpinardWeb.UserAuth, :redirect_if_user_is_authenticated},
        EpinardWeb.LiveHelpers
      ] do
      live "/users/register", UserRegistrationLive, :new
      live "/users/log_in", UserLoginLive, :new
      live "/users/reset_password", UserForgotPasswordLive, :new
      live "/users/reset_password/:token", UserResetPasswordLive, :edit
      live "/users/new_account/:token", UserNewAccountLive, :edit
    end

    post "/users/log_in", UserSessionController, :create
  end

  ## Unauthenticated Routes

  scope "/", EpinardWeb do
    pipe_through [:browser]

    get "/", PageController, :redirect_to_homepage

    delete "/users/log_out", UserSessionController, :delete

    live_session :current_user,
      on_mount: [
        {EpinardWeb.UserAuth, :mount_current_user},
        EpinardWeb.Scope,
        EpinardWeb.LiveHelpers
      ] do
      live "/users/confirm/:token", UserConfirmationLive, :edit
      live "/users/confirm", UserConfirmationInstructionsLive, :new
    end
  end

  scope "/auth", EpinardWeb do
    pipe_through :oauth

    get "/:provider", AuthController, :request
    get "/:provider/callback", AuthController, :callback
    post "/microsoft/logout", AuthController, :logout
  end

  ## Authenticated Routes

  scope "/", EpinardWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [
        {EpinardWeb.UserAuth, :ensure_authenticated},
        EpinardWeb.Scope,
        EpinardWeb.LiveHelpers
      ] do
      live "/users/profile", UserPersonalDataLive, :index
      live "/users/settings", UserSettingsLive, :edit
      live "/users/settings/confirm_email/:token", UserSettingsLive, :confirm_email

      scope "/home", HomeLive do
        live "/", Home, :home
        live "/team", Team, :team
        live "/calendar", Calendar, :calendar
        live "/event/:id", Event, :show
        live "/partnerships", Partnerships, :partnerships
      end
    end
  end

  ## Admin Routes
  pipeline :admin_layout do
    plug :put_layout, html: {EpinardWeb.Layouts, :admin}
  end

  scope "/admin", EpinardWeb do
    pipe_through [:browser, :require_authenticated_user, :admin_layout, :require_admin_user]

    get "/", AdminController, :redirect_to_dashboard

    live_session :admin_require_authenticated_user,
      on_mount: [
        {EpinardWeb.UserAuth, :ensure_authenticated},
        EpinardWeb.Scope,
        EpinardWeb.LiveHelpers
      ] do
      live "/dashboard", AdminLive.Index, :index

      scope "/users", AdminLive do
        live "/all", Users, :all
        live "/new", Users, :new
        live "/:id/edit", Users, :edit
        live "/bde", Users, :bde
        live "/lnb", Users, :lnb
      end

      scope "/events", AdminLive do
        live "/", Events, :all
        live "/new", Events, :new
        live "/:id/edit", Events, :edit
        live "/:id", Event.Show, :show
      end

      scope "/calendar", AdminLive do
        live "/", Calendar, :calendar
      end

      scope "/partnerships", AdminLive do
        live "/", Partnerships, :index
        live "/new", Partnerships, :new
        live "/:id/edit", Partnerships, :edit
      end

      scope "/demo", AdminLive do
        live "/carousel", DemoLive, :carousel
      end
    end
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:epinard, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: EpinardWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
