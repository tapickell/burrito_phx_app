defmodule PhxApp.Migrator do
  @moduledoc """
  Checks that the schema in the database is not newer than the migrations that are
  in the app. This can happen in the case of a downgrade, and we need to ensure the DB is
  consistent with the running app.
  """

  require Logger

  def cleanup(time \\ 5000) do
    if check_schema() do
      do_cleanup(time)
    end
  end

  defp check_schema do
    migrations = Ecto.Migrator.migrations(PhxApp.Repo)

    Enum.any?(migrations, fn {_state, _timestamp, file} -> file == "** FILE NOT FOUND **" end)
  end

  defp do_cleanup(time) do
    # database_path = Keyword.get(PhxApp.Repo.config(), :database)
    database_path = "db/things.sqlite"

    db_dir =
      database_path
      |> String.split("/")
      |> Enum.drop(-1)
      |> Enum.join("/")

    db_dir
    |> File.ls!()
    |> Enum.each(fn file -> File.rm(db_dir <> "/" <> file) end)

    PhxApp.Repo.disconnect_all(0)
    # yes I also hate this; have to sleep a relatively long time to make sure
    # all the old connections don't get used for the subsequent call to migrate()
    :timer.sleep(time)
  end

  def migrate do
    path = Application.app_dir(:phx_app, "priv/repo/migrations")
    Logger.info("Migrating from #{path}")
    return = Ecto.Migrator.run(PhxApp.Repo, path, :up, all: true)
    Logger.info("Migrated #{inspect(return)}")
  end
end
