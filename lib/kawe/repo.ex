defmodule Kawe.Repo do
  use Ecto.Repo,
    otp_app: :kawe,
    adapter: Ecto.Adapters.Postgres
end
