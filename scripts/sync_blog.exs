# Aggregate external project blog posts into posts/ext-*.md
# Reads [blog_sources.*] from config.toml and supports RSS 2.0 and XML sitemaps.

:inets.start()
:ssl.start()

defmodule SyncBlog do
  @user_agent ~c"altenwald-projects-blog-sync/1.0 (+https://projects.altenwald.com)"
  @months %{
    "Jan" => "01",
    "Feb" => "02",
    "Mar" => "03",
    "Apr" => "04",
    "May" => "05",
    "Jun" => "06",
    "Jul" => "07",
    "Aug" => "08",
    "Sep" => "09",
    "Oct" => "10",
    "Nov" => "11",
    "Dec" => "12"
  }

  def run(_args) do
    sources = parse_blog_sources(File.read!("config.toml"))

    # Remove previously generated external stubs so deleted/updated feeds stay clean
    "posts/ext-*.md" |> Path.wildcard() |> Enum.each(&File.rm!/1)

    total =
      Enum.reduce(sources, 0, fn {id, cfg}, count ->
        posts = fetch_source(id, cfg)
        Enum.each(posts, &write_post_stub/1)
        IO.puts("SYNC   #{String.pad_trailing(id, 12)} (#{cfg["type"]}): #{length(posts)} post(s)")
        count + length(posts)
      end)

    IO.puts("Blog sync complete: #{total} external post(s) aggregated.")
  end

  defp fetch_source(id, %{"type" => "rss", "url" => url, "name" => source_name}) do
    xml = http_get!(url)
    {doc, _} = :xmerl_scan.string(:binary.bin_to_list(xml), quiet: true)
    items = :xmerl_xpath.string(~c"//item", doc)

    Enum.map(items, fn item ->
      title = xpath_text(item, ~c"string(title)")
      link = xpath_text(item, ~c"string(link)")
      pub_date = xpath_text(item, ~c"string(pubDate)")
      author = xpath_text(item, ~c"string(author)")
      desc = xpath_text(item, ~c"string(description)") |> strip_html()

      %{
        id: "ext-#{id}-#{slugify(link)}",
        project: id,
        title: clean_single_line(title),
        date: parse_rfc2822_date(pub_date),
        author: if(author == "", do: "Manuel Rubio (Altenwald)", else: clean_single_line(author)),
        source: source_name,
        external_url: String.trim(link),
        excerpt: truncate(clean_single_line(desc), 220)
      }
    end)
  end

  defp fetch_source(id, %{"type" => "sitemap", "url" => url, "name" => source_name} = cfg) do
    prefix = cfg["path_prefix"] || "/blog/"
    default_author = cfg["author"] || "Manuel Rubio (Altenwald)"
    xml = http_get!(url)
    {doc, _} = :xmerl_scan.string(:binary.bin_to_list(xml), quiet: true)
    urls = :xmerl_xpath.string(~c"//*[local-name()='url']", doc)

    urls
    |> Enum.map(fn u ->
      loc = xpath_text(u, ~c"string(*[local-name()='loc'])") |> String.trim()
      lastmod = xpath_text(u, ~c"string(*[local-name()='lastmod'])") |> String.trim()
      {loc, lastmod}
    end)
    |> Enum.filter(fn {loc, _} ->
      uri = URI.parse(loc)
      is_binary(uri.path) and String.starts_with?(uri.path, prefix) and uri.path != prefix
    end)
    |> Enum.map(fn {loc, lastmod} ->
      html = http_get!(loc)
      title = extract_html_title(html) || slugify(loc)
      excerpt = extract_meta_desc(html) || ""

      %{
        id: "ext-#{id}-#{slugify(loc)}",
        project: id,
        title: clean_single_line(title),
        date: if(lastmod =~ ~r/^\d{4}-\d{2}-\d{2}/, do: String.slice(lastmod, 0, 10), else: "2026-01-01"),
        author: default_author,
        source: source_name,
        external_url: loc,
        excerpt: truncate(clean_single_line(excerpt), 220)
      }
    end)
  end

  defp write_post_stub(post) do
    content = """
    id          : #{post.id}
    project     : #{post.project}
    title       : #{post.title}
    date        : #{post.date}
    author      : #{post.author}
    source      : #{post.source}
    external_url: #{post.external_url}
    excerpt     : #{post.excerpt}

    Read the full article on [#{post.source}](#{post.external_url}).
    """

    File.write!("posts/#{post.id}.md", content)
  end

  defp parse_blog_sources(toml) do
    toml
    |> String.split(~r/\r?\n/)
    |> Enum.reduce({nil, %{}}, fn line, {cur, acc} ->
      trimmed = String.trim(line)

      cond do
        trimmed == "" or String.starts_with?(trimmed, "#") ->
          {cur, acc}

        Regex.match?(~r/^\[blog_sources\.([a-zA-Z0-9_-]+)\]$/, trimmed) ->
          [_, id] = Regex.run(~r/^\[blog_sources\.([a-zA-Z0-9_-]+)\]$/, trimmed)
          {id, Map.put_new(acc, id, %{})}

        String.starts_with?(trimmed, "[") ->
          {nil, acc}

        cur != nil and String.contains?(trimmed, "=") ->
          [k, v] = String.split(trimmed, "=", parts: 2)
          val = v |> String.trim() |> String.trim("\"")
          {cur, put_in(acc, [cur, String.trim(k)], val)}

        true ->
          {cur, acc}
      end
    end)
    |> elem(1)
  end

  defp xpath_text(node, expr) do
    case :xmerl_xpath.string(expr, node) do
      {:xmlObj, :string, chars} -> List.to_string(chars)
      _ -> ""
    end
  end

  defp parse_rfc2822_date(str) do
    case Regex.run(~r/\b(\d{1,2})\s+(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+(\d{4})\b/, str) do
      [_, day, mon, year] ->
        "#{year}-#{@months[mon]}-#{String.pad_leading(day, 2, "0")}"

      _ ->
        "2026-01-01"
    end
  end

  defp extract_html_title(html) do
    case Regex.run(~r/<h1[^>]*>(.*?)<\/h1>/is, html) || Regex.run(~r/<title[^>]*>(.*?)<\/title>/is, html) do
      [_, raw] -> raw |> strip_html() |> decode_entities()
      _ -> nil
    end
  end

  defp extract_meta_desc(html) do
    case Regex.run(~r/<meta[^>]+name=["']description["'][^>]+content=["']([^"']*)["']/is, html) ||
           Regex.run(~r/<meta[^>]+content=["']([^"']*)["'][^>]+name=["']description["']/is, html) do
      [_, raw] -> raw |> decode_entities()
      _ -> nil
    end
  end

  defp strip_html(s), do: Regex.replace(~r/<[^>]+>/, s, " ")

  defp decode_entities(s) do
    s
    |> String.replace("&amp;", "&")
    |> String.replace("&lt;", "<")
    |> String.replace("&gt;", ">")
    |> String.replace("&quot;", "\"")
    |> String.replace("&#39;", "'")
    |> String.replace("&#039;", "'")
  end

  defp clean_single_line(s), do: s |> String.replace(~r/\s+/, " ") |> String.trim()

  defp truncate(s, max) when byte_size(s) <= max, do: s
  defp truncate(s, max), do: String.slice(s, 0, max - 1) <> "…"

  defp slugify(url) do
    url
    |> URI.parse()
    |> Map.get(:path, "")
    |> String.trim("/")
    |> String.split("/")
    |> List.last()
    |> String.replace(~r/[^a-zA-Z0-9_-]+/, "-")
  end

  defp http_get!(url) do
    headers = [{~c"user-agent", @user_agent}]

    http_opts = [
      timeout: 15_000,
      ssl: [
        verify: :verify_peer,
        cacerts: :public_key.cacerts_get(),
        customize_hostname_check: [
          match_fun: :public_key.pkix_verify_hostname_match_fun(:https)
        ]
      ]
    ]

    case :httpc.request(:get, {String.to_charlist(url), headers}, http_opts, body_format: :binary) do
      {:ok, {{_, 200, _}, _resp_headers, body}} -> body
      {:ok, {{_, status, _}, _resp_headers, _body}} -> raise "HTTP #{status} for #{url}"
      {:error, reason} -> raise "HTTP error for #{url}: #{inspect(reason)}"
    end
  end
end

SyncBlog.run(System.argv())
