defmodule FamilyApp.Repo do
  use Ecto.Repo,
    otp_app: :family_app,
    adapter: Ecto.Adapters.Postgres
end
