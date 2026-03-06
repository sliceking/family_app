defmodule FamilyApp.Repo.Migrations.AddImagePathToPosts do
  use Ecto.Migration

  def change do
    alter table(:posts) do
      add :image_path, :string
    end
  end
end
