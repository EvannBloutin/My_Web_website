defmodule EpinardWeb.AuthController do
  @moduledoc """
  The AuthController handles authentication via Microsoft OAuth using Ueberauth.
  It manages the OAuth request and callback phases, user creation, and login.
  """
  use EpinardWeb, :controller

  alias EpinardWeb.UserAuth
  plug Ueberauth

  require Logger

  @doc "Handles the OAuth request phase."
  def request(conn, _params) do
    conn
  end

  def callback(conn, params) do
    _state_cookie = Map.get(conn.req_cookies, "ueberauth.state_param")

    case conn.assigns do
      %{ueberauth_auth: auth} ->
        handle_successful_auth(conn, auth)

      %{ueberauth_failure: fails} ->
        handle_auth_failure(conn, params, fails)

      _ ->
        Logger.error("No ueberauth_auth or ueberauth_failure in assigns")

        conn
        |> put_flash(:error, "Erreur inattendue lors de l'authentification")
        |> redirect(to: "/users/log_in")
    end
  end

  defp handle_successful_auth(conn, auth) do
    avatar_url = get_user_avatar(auth)

    user_info = %{
      email: auth.info.email,
      name: auth.info.name,
      provider: auth.provider,
      uid: auth.uid,
      avatar_url: avatar_url
    }

    user =
      case Epinard.Accounts.get_user_by_email(user_info.email) do
        nil ->
          {:ok, user} =
            Epinard.Accounts.create_user(%{
              email: user_info.email,
              name: user_info.name,
              provider: to_string(user_info.provider),
              uid: user_info.uid,
              avatar_url: user_info.avatar_url,
              confirmed_at: DateTime.utc_now(),
              role: :viewer,
              password: :crypto.strong_rand_bytes(32) |> Base.encode64()
            })

          user

        user ->
          user
      end

    conn
    |> UserAuth.log_in_user(user)
    |> put_flash(:info, "Authentification Microsoft réussie !")
    |> redirect(to: "/home")
  end

  defp handle_auth_failure(conn, params, _fails) do
    error_message =
      case params do
        %{"error" => "invalid_request", "error_description" => desc} ->
          if String.contains?(desc, "multi-tenant") do
            "Configuration Azure AD incorrecte. Contactez l'administrateur."
          else
            "Erreur Microsoft: invalid_request - #{desc}"
          end

        %{"error" => error, "error_description" => desc} ->
          "Erreur Microsoft: #{error} - #{desc}"

        _ ->
          "Échec de l'authentification Microsoft."
      end

    conn
    |> put_flash(:error, error_message)
    |> redirect(to: "/users/log_in")
  end

  @doc "Handles Microsoft logout callback"
  def logout(conn, _params) do
    conn
    |> configure_session(drop: true)
    |> put_flash(:info, "Déconnexion réussie")
    |> redirect(to: "/")
  end

  defp get_user_avatar(auth) do
    case auth.credentials.token do
      nil ->
        auth.info.image || nil

      token ->
        headers = [{"authorization", "Bearer #{token}"}]

        request =
          Finch.build(:get, "https://graph.microsoft.com/v1.0/me/photo/$value", headers)

        case Finch.request(request, Epinard.Finch) do
          {:ok, %Finch.Response{status: 200, body: photo_binary}} ->
            save_avatar_and_get_url(photo_binary, auth.uid)

          {:ok, %Finch.Response{status: 404}} ->
            auth.info.image || nil

          {:error, reason} ->
            Logger.warning("Erreur lors de la récupération de la photo: #{inspect(reason)}")
            auth.info.image || nil
        end
    end
  end

  defp save_avatar_and_get_url(photo_binary, uid) do
    try do
      content_hash = :crypto.hash(:sha256, photo_binary) |> Base.encode16(case: :lower)
      filename = "avatar_#{uid}_#{String.slice(content_hash, 0, 12)}.jpg"

      upload_dir =
        Path.join([Application.app_dir(:epinard, "priv"), "static", "uploads", "avatars"])

      File.mkdir_p!(upload_dir)
      file_path = Path.join(upload_dir, filename)

      case File.exists?(file_path) do
        true ->
          "/uploads/avatars/#{filename}"

        false ->
          cleanup_old_avatars(upload_dir, uid)

          case File.write(file_path, photo_binary) do
            :ok ->
              "/uploads/avatars/#{filename}"

            {:error, reason} ->
              Logger.error("Erreur lors de la sauvegarde de l'avatar: #{inspect(reason)}")
              nil
          end
      end
    rescue
      error ->
        Logger.error("Erreur lors de la création de l'avatar: #{inspect(error)}")
        nil
    end
  end

  defp cleanup_old_avatars(upload_dir, uid) do
    try do
      upload_dir
      |> File.ls!()
      |> Enum.filter(&String.starts_with?(&1, "avatar_#{uid}_"))
      |> Enum.each(fn old_file ->
        File.rm(Path.join(upload_dir, old_file))
      end)
    rescue
      _ -> :ok
    end
  end
end
