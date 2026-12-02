# Sync project versions in projects/*.md from Hex.pm (or GitHub fallback).
# Fails strictly (exit 1) without modifying any file if any project's version
# cannot be fetched or parsed as a valid SemVer string.

:inets.start()
:ssl.start()

defmodule SyncVersions do
  @semver_re ~r/^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$/
  @user_agent ~c"altenwald-projects-sync/1.0 (+https://projects.altenwald.com)"

  def run(args) do
    dry_run? = "--dry-run" in args

    files =
      "projects/*.md"
      |> Path.wildcard()
      |> Enum.sort()

    if files == [] do
      IO.puts(:stderr, "ERROR: No projects/*.md files found")
      System.halt(1)
    end

    pending =
      Enum.reduce(files, [], fn path, acc ->
        content = File.read!(path)
        meta = parse_frontmatter(content)
        pid = meta["id"] || Path.basename(path)
        current = meta["version"] || fail("[#{pid}]: missing 'version' field in #{path}")

        if String.downcase(meta["sync"] || "true") == "false" do
          IO.puts("SKIP   #{String.pad_trailing(pid, 12)} (sync=false): #{current}")
          acc
        else
          {source, latest} = fetch_version(pid, meta)

          if latest != current do
            updated = replace_version(pid, path, content, latest)
            IO.puts("UPDATE #{String.pad_trailing(pid, 12)} (#{source}): #{current} -> #{latest}")
            [{path, updated} | acc]
          else
            IO.puts("OK     #{String.pad_trailing(pid, 12)} (#{source}): #{current}")
            acc
          end
        end
      end)

    if dry_run? do
      IO.puts("Dry-run complete: #{length(pending)} file(s) would be updated.")
    else
      Enum.each(pending, fn {path, updated} -> File.write!(path, updated) end)
      IO.puts("Sync complete: #{length(pending)} file(s) updated.")
    end
  end

  defp fetch_version(pid, %{"hex" => hex_url}) when hex_url != "" do
    pkg = hex_url |> String.trim_trailing("/") |> String.split("/") |> List.last()

    data =
      "https://hex.pm/api/packages/#{pkg}"
      |> http_get!()
      |> :json.decode()

    version =
      data["latest_stable_version"] ||
        data["latest_version"] ||
        get_in(data, ["releases", Access.at(0), "version"])

    unless is_binary(version) and Regex.match?(@semver_re, version) do
      fail("[#{pid}]: invalid Hex version for #{pkg}: #{inspect(version)}")
    end

    {"hex.pm", version}
  end

  defp fetch_version(pid, %{"github" => gh_url}) when gh_url != "" do
    slug =
      gh_url
      |> String.replace_prefix("https://github.com/", "")
      |> String.trim("/")

    version =
      fetch_raw_version(slug) ||
        fetch_tag_version(slug) ||
        fail("[#{pid}]: could not determine SemVer version from GitHub for #{slug}")

    {"github", version}
  end

  defp fetch_version(pid, _meta) do
    fail("[#{pid}]: neither 'hex' nor 'github' URL is defined")
  end

  defp fetch_raw_version(slug) do
    candidates = [
      {"mix.exs", ~r/(?:@version\s+|version:\s*)"([^"]+)"/},
      {"gleam.toml", ~r/^version\s*=\s*"([^"]+)"/m}
    ]

    Enum.find_value(["main", "master"], fn branch ->
      Enum.find_value(candidates, fn {file, regex} ->
        url = "https://raw.githubusercontent.com/#{slug}/#{branch}/#{file}"

        case http_get(url) do
          {:ok, body} ->
            case Regex.run(regex, body) do
              [_, ver] -> if Regex.match?(@semver_re, ver), do: ver
              _ -> nil
            end

          {:error, 404} ->
            nil

          {:error, reason} ->
            fail("HTTP error fetching #{url}: #{inspect(reason)}")
        end
      end)
    end)
  end

  defp fetch_tag_version(slug) do
    url = "https://api.github.com/repos/#{slug}/tags?per_page=5"
    tags = url |> http_get!() |> :json.decode()

    Enum.find_value(tags, fn tag ->
      name = tag["name"] |> to_string() |> String.trim_leading("v")
      if Regex.match?(@semver_re, name), do: name
    end)
  end

  defp http_get!(url) do
    case http_get(url) do
      {:ok, body} -> body
      {:error, reason} -> fail("HTTP error fetching #{url}: #{inspect(reason)}")
    end
  end

  defp http_get(url) do
    headers =
      [{~c"user-agent", @user_agent}, {~c"accept", ~c"application/json, text/plain"}] ++
        github_auth_header(url)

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
      {:ok, {{_, 200, _}, _resp_headers, body}} -> {:ok, body}
      {:ok, {{_, status, _}, _resp_headers, _body}} -> {:error, status}
      {:error, reason} -> {:error, reason}
    end
  end

  defp github_auth_header(url) do
    with true <- String.contains?(url, "api.github.com"),
         token when is_binary(token) and token != "" <- System.get_env("GITHUB_TOKEN") do
      [{~c"authorization", String.to_charlist("Bearer #{token}")}]
    else
      _ -> []
    end
  end

  defp parse_frontmatter(content) do
    content
    |> String.split(~r/\r?\n/)
    |> Enum.take_while(&(String.trim(&1) != ""))
    |> Enum.reduce(%{}, fn line, acc ->
      case String.split(line, ":", parts: 2) do
        [k, v] -> Map.put(acc, String.trim(k), String.trim(v))
        _ -> acc
      end
    end)
  end

  defp replace_version(pid, path, content, latest) do
    if Regex.match?(~r/^version\s*:\s*.*$/m, content) do
      Regex.replace(~r/^(version\s*:\s*).*$/m, content, "\\g{1}#{latest}", global: false)
    else
      fail("[#{pid}]: could not replace version line in #{path}")
    end
  end

  defp fail(msg) do
    IO.puts(:stderr, "ERROR #{msg}")
    System.halt(1)
  end
end

SyncVersions.run(System.argv())
