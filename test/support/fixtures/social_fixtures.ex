defmodule FamilyApp.SocialFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `FamilyApp.Social` context.
  """

  @doc """
  Generate a post.
  """
  def post_fixture(attrs \\ %{}) do
    {:ok, post} =
      attrs
      |> Enum.into(%{
        caption: "some caption"
      })
      |> FamilyApp.Social.create_post()

    post
  end
end
