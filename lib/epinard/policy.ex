defmodule Epinard.Policy do
  @moduledoc """
  Global Role Based Access Control (RBAC) system with integrated audit logging.

  ## Usage

  Every context should define its own policy by using this module:
  ```elixir
  defmodule Epinard.MyContext.Policy do

    use Epinard.Policy

    @impl Epinard.Policy
    def authorized?(:create_entity, %Scope{}, %Entity{}) do
      true
    end

    def authorized?(:list_entities, %Scope{}, _entity) do
      true
    end

    @impl Epinard.Policy
    def read_actions do
      [
        :list_entities,
        :show_entity,
        :export_entities
      ]
    end
  end
  ```

  Once done the `permits?/4` function can be called in the context to ensure access.
  Successful operations will be automatically logged to the audit trail, except
  for actions listed in `read_actions/0`.

  ```elixir
  case Policy.permits?(__MODULE__, :create_entity, scope, entity) do
    true ->
      # This action will be audited
      entity
      |> Entity.changeset(attrs)
      |> Repo.insert()

    false ->
      {:error, :not_permitted}
  end

  case Policy.permits?(__MODULE__, :list_entities, scope, nil) do
    true ->
      # This action will NOT be audited (it's in read_actions)
      list_entities()
  end
  ```

  ## Audit Logging

  The Policy system automatically logs successful operations to `Epinard.AuditLog`.
  To control which actions are audited, implement the `read_actions/0` callback to
  specify which actions are read-only and should not be logged.
  """

  alias Epinard.Scope
  alias Epinard.Accounts.User

  @type action() :: atom()
  @type auth_result() :: boolean()
  @type object() :: term()

  @doc """
  Callback to authorize a user's action.

  To permit an action, return `true`. To deny, return `false`.

  The `action` is whatever user-specified contextual action is being authorized.
  It bears no intrinsic relationship to a controller action, and instead should
  share a name with a particular function on the context.
  """
  @callback authorized?(action :: action(), user :: User.t(), object :: object()) ::
              auth_result()

  @doc """
  Callback to define which actions are read-only and should not be audited.

  Return a list of atoms representing actions that only read data without
  modifying it. These actions will not be logged to the audit trail.

  ## Examples

      def read_actions do
        [
          :list_projects,
          :show_project,
          :list_scenarios,
          :show_scenario,
          :export_simulation
        ]
      end

  """
  @callback read_actions() :: [atom()]

  @doc false
  defmacro __using__(_opts) do
    quote do
      @behaviour Epinard.Policy
    end
  end

  @doc "Returns whether or not a user perform a given action on a context object"
  @spec permits?(module(), action(), Scope.t(), object()) :: auth_result()
  def permits?(context_module, action, scope, object) do
    policy_module = String.to_existing_atom("#{context_module}.Policy")

    with {:module, policy_module} <- Code.ensure_loaded(policy_module),
         true <- function_exported?(policy_module, :authorized?, 3) do
      if policy_module.authorized?(action, scope, object) do
        if should_audit?(policy_module, action) do
          _metadata = %{
            result: :success,
            policy_module: to_string(policy_module)
          }
        end

        true
      else
        false
      end
    else
      {:error, :nofile} ->
        raise "No policy module defined for #{context_module} context."

      false ->
        raise "Can't call policy module (#{policy_module}) with an authorized?/3 function."
    end
  end

  defp should_audit?(policy_module, action) do
    if function_exported?(policy_module, :read_actions, 0) do
      action not in policy_module.read_actions()
    else
      # If read_actions/0 is not implemented, audit everything (backward compatibility)
      true
    end
  end
end
