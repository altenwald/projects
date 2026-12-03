import Lambdapad

blog do
  defp build_section(lang_id, category \\ nil) do
    fn projects, config ->
      lang_meta = config["languages"][lang_id]

      meta =
        if is_nil(category) do
          lang_meta
        else
          config["elixir_categories"][category]
        end

      lang_name = lang_meta["name"]

      items =
        projects
        |> Enum.filter(fn p ->
          p["language"] == lang_name and
            (is_nil(category) or category == "all" or p["category"] == category)
        end)
        |> Enum.sort_by(&String.to_integer(&1["order"]))

      %{
        "title" => meta["title"] || meta["name"],
        "pill" => meta["pill"],
        "heading" => meta["heading"],
        "desc" => meta["desc"],
        "active_lang" => lang_id,
        "active_cat" => category || "all",
        "empty" => meta["empty"] || "No projects published yet. Check back soon!",
        "items" => items
      }
    end
  end

  config do
    set transform: fn(config) ->
      lang_nav =
        config["languages"]
        |> Map.values()
        |> Enum.sort_by(& &1["order"])

      elixir_cat_nav =
        config["elixir_categories"]
        |> Map.values()
        |> Enum.sort_by(& &1["order"])

      project_logos =
        "projects/*.md"
        |> Path.wildcard()
        |> Enum.reduce(%{}, fn path, acc ->
          meta =
            path
            |> File.read!()
            |> String.split(~r/\r?\n/)
            |> Enum.take_while(&(String.trim(&1) != ""))
            |> Enum.reduce(%{}, fn line, m ->
              case String.split(line, ":", parts: 2) do
                [k, v] -> Map.put(m, String.trim(k), String.trim(v))
                _ -> m
              end
            end)

          if meta["id"] && meta["logo"], do: Map.put(acc, meta["id"], meta["logo"]), else: acc
        end)

      config
      |> Map.put("site_root", config["blog"]["url"])
      |> Map.put("lang_nav", lang_nav)
      |> Map.put("elixir_cat_nav", elixir_cat_nav)
      |> Map.put("project_logos", project_logos)
    end
  end

  assets "cname" do
    set from: "assets/CNAME"
    set to: "site/CNAME"
  end

  assets "css" do
    set from: "assets/*.css"
    set to: "site/css"
  end

  assets "logos" do
    set from: "assets/logos/*"
    set to: "site/images/logos"
  end

  assets "favicon" do
    set from: "assets/favicon/*"
    set to: "site/favicon"
  end

  assets "og_root" do
    set from: "assets/og/*.png"
    set to: "site/images/og"
  end

  assets "og_projects" do
    set from: "assets/og/projects/*.png"
    set to: "site/images/og/projects"
  end

  assets "og_blog" do
    set from: "assets/og/blog/*.png"
    set to: "site/images/og/blog"
  end

  assets "x_root" do
    set from: "assets/x/*.png"
    set to: "site/images/x"
  end

  assets "x_projects" do
    set from: "assets/x/projects/*.png"
    set to: "site/images/x/projects"
  end

  assets "x_blog" do
    set from: "assets/x/blog/*.png"
    set to: "site/images/x/blog"
  end

  source projects: "projects/*.md"
  source posts: "posts/*.md"

  pages "index" do
    set from: :projects
    set index: true
    set paginated: fn(_items, config) -> config["blog"]["per_page"] || 10 end
    set template: "changelog.html"
    set uri: fn
      1, _vars -> "/"
      index, _vars -> "/page/#{index}/"
    end
    set var_name: "events"
    set transform_on_page: fn(projects, _config) ->
      release_events =
        projects
        |> Enum.filter(&is_binary(&1["released"]))
        |> Enum.map(fn p ->
          %{
            "kind" => "release",
            "date" => p["released"],
            "title" => "#{p["title"]} v#{p["version"]}",
            "summary" => p["tagline"],
            "badge" => p["language"],
            "logo" => p["logo"],
            "url" => "/projects/#{p["id"]}/",
            "external" => false,
            "cta" => "View project"
          }
        end)

      project_logos = Map.new(projects, &{&1["id"], &1["logo"]})

      post_events =
        "posts/*.md"
        |> Path.wildcard()
        |> Enum.map(fn path ->
          meta =
            path
            |> File.read!()
            |> String.split(~r/\r?\n/)
            |> Enum.take_while(&(String.trim(&1) != ""))
            |> Enum.reduce(%{}, fn line, acc ->
              case String.split(line, ":", parts: 2) do
                [k, v] -> Map.put(acc, String.trim(k), String.trim(v))
                _ -> acc
              end
            end)

          ext_url = meta["external_url"]
          logo = project_logos[meta["project"]] || meta["logo"] || "altenwald_icon.png"

          %{
            "kind" => "post",
            "date" => meta["date"] || "2026-01-01",
            "title" => meta["title"],
            "summary" => meta["excerpt"] || "",
            "badge" => meta["source"] || "Blog",
            "logo" => logo,
            "url" => ext_url || "/blog/#{meta["id"]}/",
            "external" => is_binary(ext_url) and ext_url != "",
            "cta" => if(is_binary(ext_url) and ext_url != "", do: "Read on #{meta["source"]}", else: "Read article")
          }
        end)

      (release_events ++ post_events)
      |> Enum.sort_by(& &1["date"], :desc)
    end
  end

  pages "elixir" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/elixir"
    set var_name: "section"
    set transform_on_page: build_section("elixir")
  end

  pages "elixir-0-deps" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/elixir/0-deps"
    set var_name: "section"
    set transform_on_page: build_section("elixir", "0-deps")
  end

  pages "elixir-apis" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/elixir/apis"
    set var_name: "section"
    set transform_on_page: build_section("elixir", "apis")
  end

  pages "elixir-xml" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/elixir/xml"
    set var_name: "section"
    set transform_on_page: build_section("elixir", "xml")
  end

  pages "elixir-xmpp" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/elixir/xmpp"
    set var_name: "section"
    set transform_on_page: build_section("elixir", "xmpp")
  end

  pages "elixir-apps" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/elixir/apps"
    set var_name: "section"
    set transform_on_page: build_section("elixir", "apps")
  end

  pages "erlang" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/erlang"
    set var_name: "section"
    set transform_on_page: build_section("erlang")
  end

  pages "gleam" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/gleam"
    set var_name: "section"
    set transform_on_page: build_section("gleam")
  end

  pages "go" do
    set from: :projects
    set index: true
    set template: "projects_list.html"
    set uri: "/go"
    set var_name: "section"
    set transform_on_page: build_section("go")
  end

  pages "project" do
    set from: :projects
    set template: "project.html"
    set uri: "/projects/{{project.id}}"
    set var_name: "project"
  end

  pages "blog" do
    set from: :posts
    set index: true
    set paginated: fn(_items, config) -> config["blog"]["per_page"] || 10 end
    set template: "posts.html"
    set uri: fn
      1, _vars -> "/blog/"
      index, _vars -> "/blog/page/#{index}/"
    end
    set var_name: "posts"
    set transform_on_page: fn(posts, config) ->
      project_logos = config["project_logos"] || %{}

      posts
      |> Enum.map(fn post ->
        logo = project_logos[post["project"]] || post["logo"] || "altenwald_icon.png"
        Map.put(post, "logo", logo)
      end)
      |> Enum.sort_by(& &1["date"], :desc)
    end
  end

  pages "post" do
    set from: :posts
    set template: "post.html"
    set uri: "/blog/{{post.id}}"
    set var_name: "post"
    set transform_on_page: fn(posts, config) ->
      project_logos = config["project_logos"] || %{}

      posts
      |> Enum.reject(&Map.has_key?(&1, "external_url"))
      |> Enum.map(fn post ->
        logo = project_logos[post["project"]] || post["logo"] || "altenwald_icon.png"
        Map.put(post, "logo", logo)
      end)
    end
  end

  pages "support" do
    set index: true
    set template: "support.html"
    set uri: "/support"
  end

  pages "sitemap" do
    set from: :projects
    set index: true
    set var_name: "sitemap"
    set uri: "/sitemap.xml"
    set uri_type: :file
    set template: "sitemap.xml"
    set transform_on_page: fn(projects, _config) ->
      local_posts =
        "posts/*.md"
        |> Path.wildcard()
        |> Enum.reject(&String.starts_with?(Path.basename(&1), "ext-"))
        |> Enum.map(fn path ->
          meta =
            path
            |> File.read!()
            |> String.split(~r/\r?\n/)
            |> Enum.take_while(&(String.trim(&1) != ""))
            |> Enum.reduce(%{}, fn line, acc ->
              case String.split(line, ":", parts: 2) do
                [k, v] -> Map.put(acc, String.trim(k), String.trim(v))
                _ -> acc
              end
            end)

          %{"id" => meta["id"], "date" => meta["date"]}
        end)
        |> Enum.sort_by(& &1["date"], :desc)

      %{
        "projects" => Enum.sort_by(projects, &String.to_integer(&1["order"])),
        "posts" => local_posts
      }
    end
  end
end
