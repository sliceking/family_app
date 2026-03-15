defmodule FamilyAppWeb.PostLive.Index do
  use FamilyAppWeb, :live_view

  alias FamilyApp.Social

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Posts
        <:actions>
          <.button variant="primary" navigate={~p"/posts/new"}>
            <.icon name="hero-plus" /> New Post
          </.button>
        </:actions>
      </.header>

      <div id="posts" phx-update="stream" class="max-w-lg mx-auto py-8 space-y-8">
        <h1 class="text-2xl font-bold">Family Feed</h1>
        <%= for {id, post} <- @streams.posts do %>
          <div
            id={id}
            class="bg-white border rounded-xl shadow-sm overflow-hidden transition-all duration-300 hover:shadow-md"
          >
            
    <!-- Header -->
            <div class="flex items-center gap-3 p-4">
              <img
                src="https://api.dicebear.com/7.x/initials/svg?seed={post.user.email}"
                class="w-10 h-10 rounded-full bg-gray-200"
              />

              <div class="flex flex-col">
                <span class="font-semibold text-sm">
                  {post.user.email}
                </span>

                <span class="text-xs text-gray-500">
                  {Calendar.strftime(post.inserted_at, "%b %d · %H:%M")}
                </span>
              </div>
            </div>

            <%= if Enum.empty?(@streams.posts.inserts) do %>
              <div class="text-center text-gray-500 py-20">
                No posts yet. Be the first to share something 📸
              </div>
            <% end %>
            
    <!-- Image -->
            <%= if post.image_path do %>
              <img
                src={post.image_path}
                class="w-full max-h-[500px] object-cover"
              />
            <% end %>
            
    <!-- Actions -->
            <div class="p-4 space-y-2">
              <div class="p-4 flex items-center gap-4 text-sm">
                <% liked =
                  Enum.any?(post.likes, fn like ->
                    like.user_id == @current_scope.user.id
                  end) %>

                <button
                  phx-click="like"
                  phx-value-id={post.id}
                  class={["flex items-center gap-1", liked && "text-red-500"]}
                >
                  <%= if liked do %>
                    ❤️
                  <% else %>
                    🤍
                  <% end %>
                </button>

                <span>
                  {length(post.likes)} likes
                </span>
              </div>

              <%!-- comments --%>
              <div class="px-4 pb-3 space-y-2">
                <%= for comment <- post.comments do %>
                  <div class="text-sm">
                    <span class="font-semibold">
                      {comment.user.email}
                    </span>
                    <span class="ml-2">
                      {comment.body}
                    </span>
                  </div>
                <% end %>
              </div>
              <form phx-submit="comment" phx-value-id={post.id} class="flex border-t p-3">
                <input
                  name="body"
                  placeholder="Add a comment..."
                  class="flex-1 outline-none text-sm"
                />

                <button class="text-blue-500 font-semibold">
                  Post
                </button>
              </form>
              
    <!-- Caption -->
              <div class="text-sm">
                <span class="font-semibold">{post.user.email}</span>
                <span class="ml-2">{post.caption}</span>
              </div>
            </div>
          </div>
        <% end %>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(FamilyApp.PubSub, "posts")
    end

    {:ok,
     socket
     |> assign(:page_title, "Listing Posts")
     |> stream(:posts, Social.list_posts())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    post = Social.get_post!(id)
    {:ok, _} = Social.delete_post(post)

    {:noreply, stream_delete(socket, :posts, post)}
  end

  def handle_event("like", %{"id" => id}, socket) do
    user = socket.assigns.current_scope.user
    post = Social.get_post!(id)

    Social.toggle_like(user, post)

    {:noreply, socket}
  end

  def handle_event("comment", %{"id" => id, "body" => body}, socket) do
    user = socket.assigns.current_scope.user
    post = Social.get_post!(id)

    Social.create_comment(user, post, body)

    {:noreply, socket}
  end

  def handle_info({:post_liked, post_id}, socket) do
    post = Social.get_post!(post_id)

    {:noreply, stream_insert(socket, :posts, post)}
  end

  @impl true
  def handle_info({:post_created, post}, socket) do
    {:noreply, stream_insert(socket, :posts, post, at: 0)}
  end

  def handle_info({:comment_created, post_id, _comment}, socket) do
    post = Social.get_post!(post_id)

    {:noreply, stream_insert(socket, :posts, post)}
  end
end
