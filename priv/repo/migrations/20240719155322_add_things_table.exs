defmodule PhxApp.Repo.Migrations.AddThingsTable do
  use Ecto.Migration

  def change do
    create_if_not_exists table(:things, primary_key: false) do
      add :thing_id, :binary_id, primary_key: true
      add :thing_name, :string, size: 255
      add :thing_path, :string, size: 1000
      add :thing_count, :integer, default: 0
      timestamps(inserted_at: :scanned_at, updated_at: :uploaded_at, type: :utc_datetime)
    end
  end
end
