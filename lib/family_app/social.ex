defmodule FamilyApp.Social do
  @moduledoc """
  The Social context.
  """

  import Ecto.Query, warn: false
  alias FamilyApp.Repo

  alias FamilyApp.Social.Post
  alias FamilyApp.Social.Like
  alias FamilyApp.Social.Comment

  def list_posts do
    from(p in Post,
      order_by: [desc: p.inserted_at],
      preload: [:user, :likes, comments: :user]
    )
    |> Repo.all()
  end

  def get_post!(id) do
    Post
    |> Repo.get!(id)
    |> Repo.preload([:user, :likes, comments: :user])
  end

  def create_post(attrs \\ %{}) do
    case %Post{}
         |> Post.changeset(attrs)
         |> Repo.insert() do
      {:ok, post} ->
        post = Repo.preload(post, :user)

        Phoenix.PubSub.broadcast(
          FamilyApp.PubSub,
          "posts",
          {:post_created, post}
        )

        {:ok, post}

      error ->
        error
    end
  end

  def update_post(%Post{} = post, attrs) do
    post
    |> Post.changeset(attrs)
    |> Repo.update()
  end

  def delete_post(%Post{} = post) do
    Repo.delete(post)
  end

  def change_post(%Post{} = post, attrs \\ %{}) do
    Post.changeset(post, attrs)
  end

  def toggle_like(user, post) do
    existing =
      Repo.get_by(Like,
        user_id: user.id,
        post_id: post.id
      )

    case existing do
      nil ->
        %Like{}
        |> Like.changeset(%{user_id: user.id, post_id: post.id})
        |> Repo.insert()

      like ->
        Repo.delete(like)
    end
    |> case do
      {:ok, _} ->
        Phoenix.PubSub.broadcast(
          FamilyApp.PubSub,
          "posts",
          {:post_liked, post.id}
        )

        :ok

      error ->
        error
    end
  end

  def count_likes(post_id) do
    from(l in Like, where: l.post_id == ^post_id)
    |> Repo.aggregate(:count)
  end

  def create_comment(user, post, body) do
    %Comment{}
    |> Comment.changeset(%{
      body: body,
      user_id: user.id,
      post_id: post.id
    })
    |> Repo.insert()
    |> case do
      {:ok, comment} ->
        comment = Repo.preload(comment, :user)

        Phoenix.PubSub.broadcast(
          FamilyApp.PubSub,
          "posts",
          {:comment_created, post.id, comment}
        )

        {:ok, comment}

      error ->
        error
    end
  end
end
