#!/usr/bin/env elixir
Mix.install([
  {:resvg, "~> 0.5"}
])

defmodule Projects.OgImage do
  @moduledoc """
  Generates dynamic OpenGraph (1200x630) and X/Twitter (800x418) card PNGs
  for Altenwald Projects, local blog posts, and the default site card.
  """

  @gradients [
    {"azul-indigo", "#1E3A8A", "#0284C7"},
    {"violeta-azul", "#4C1D95", "#2563EB"},
    {"teal-navy", "#0F172A", "#0D9488"},
    {"indigo-navy", "#1B3566", "#1D4ED8"}
  ]

  @og %{
    w: 1200,
    h: 630,
    padding: 80,
    logo_w: 190,
    logo_h: 54,
    logo_x: 930,
    logo_y: 36,
    title_top: 125,
    title_bottom: 430,
    font_sizes: [{68, 86}, {58, 74}, {48, 62}, {40, 52}],
    separator_y: 472,
    separator_x2: 880,
    date_y: 522,
    date_size: 26,
    meta_y: 566,
    meta_size: 22,
    featured_size: 184,
    featured_x: 936,
    featured_y: 392
  }

  @x %{
    w: 800,
    h: 418,
    padding: 54,
    logo_w: 130,
    logo_h: 38,
    logo_x: 616,
    logo_y: 24,
    title_top: 86,
    title_bottom: 288,
    font_sizes: [{46, 58}, {38, 48}, {32, 42}, {28, 36}],
    separator_y: 314,
    separator_x2: 585,
    date_y: 348,
    date_size: 18,
    meta_y: 378,
    meta_size: 15,
    featured_size: 122,
    featured_x: 624,
    featured_y: 260
  }

  def generate_og(card, logos_dir), do: generate(card, logos_dir, @og)
  def generate_x(card, logos_dir), do: generate(card, logos_dir, @x)

  defp generate(card, logos_dir, cfg) do
    brand_logo = encode_file(Path.join(logos_dir, "altenwald_dark.png"))
    featured = if card.logo, do: encode_file(Path.join(logos_dir, card.logo)), else: nil
    gradient = pick_gradient(card.id)
    {font_size, line_height, lines} = fit_title(card.title, cfg)
    first_y = title_first_y(lines, font_size, line_height, cfg)

    render_svg(
      brand_logo,
      featured,
      card.eyebrow,
      lines,
      font_size,
      line_height,
      first_y,
      card.line1,
      card.line2,
      gradient,
      cfg
    )
  end

  defp pick_gradient(id) do
    idx = :erlang.phash2(id, length(@gradients))
    Enum.at(@gradients, idx)
  end

  defp encode_file(path) do
    if File.exists?(path) do
      mime =
        case Path.extname(path) do
          ".svg" -> "image/svg+xml"
          ".jpg" -> "image/jpeg"
          ".jpeg" -> "image/jpeg"
          _ -> "image/png"
        end

      "data:#{mime};base64,#{Base.encode64(File.read!(path))}"
    else
      nil
    end
  end

  defp fit_title(text, cfg) do
    {fs, lh} =
      Enum.find(cfg.font_sizes, List.last(cfg.font_sizes), fn {fs, _lh} ->
        length(wrap_text(text, chars_per_line(fs, cfg))) <= 4
      end)

    {fs, lh, wrap_text(text, chars_per_line(fs, cfg))}
  end

  defp chars_per_line(font_size, cfg) do
    avail = cfg.w - 2 * cfg.padding
    floor(avail / (font_size * 0.56))
  end

  defp wrap_text(text, max_chars) do
    {lines, last} =
      text
      |> String.split(~r/\s+/)
      |> Enum.reduce({[], ""}, fn word, {lines, current} ->
        candidate = if current == "", do: word, else: "#{current} #{word}"

        if String.length(candidate) > max_chars,
          do: {[current | lines], word},
          else: {lines, candidate}
      end)

    Enum.reverse(if last != "", do: [last | lines], else: lines)
  end

  defp title_first_y(lines, font_size, line_height, cfg) do
    n = length(lines)
    center_y = div(cfg.title_top + cfg.title_bottom, 2)
    block_h = font_size + (n - 1) * line_height
    center_y - div(block_h, 2) + round(font_size * 0.75)
  end

  defp render_tspans([first | rest], x, y, lh) do
    first_span = ~s(<tspan x="#{x}" y="#{y}">#{escape(first)}</tspan>)

    rest_spans =
      Enum.map_join(rest, "", fn line ->
        ~s(<tspan x="#{x}" dy="#{lh}">#{escape(line)}</tspan>)
      end)

    first_span <> rest_spans
  end

  defp escape(text) do
    text
    |> to_string()
    |> String.replace("&", "&amp;")
    |> String.replace("<", "&lt;")
    |> String.replace(">", "&gt;")
  end

  defp render_svg(brand_logo, featured, eyebrow, lines, font_size, line_height, first_y, line1, line2, {grad_id, c1, c2}, cfg) do
    logo_tag =
      if brand_logo do
        ~s(<image href="#{brand_logo}" x="#{cfg.logo_x}" y="#{cfg.logo_y}" width="#{cfg.logo_w}" height="#{cfg.logo_h}" preserveAspectRatio="xMaxYMin meet"/>)
      else
        ""
      end

    featured_tag =
      if featured do
        pad = div(cfg.featured_size, 8)
        inner = cfg.featured_size - 2 * pad
        r = div(cfg.featured_size, 6)

        """
        <rect x="#{cfg.featured_x}" y="#{cfg.featured_y}" width="#{cfg.featured_size}" height="#{cfg.featured_size}" rx="#{r}" fill="white" fill-opacity="0.95"/>
        <image href="#{featured}" x="#{cfg.featured_x + pad}" y="#{cfg.featured_y + pad}" width="#{inner}" height="#{inner}" preserveAspectRatio="xMidYMid meet"/>
        """
      else
        ""
      end

    line2_tag =
      if line2 != "" do
        ~s(<text x="#{cfg.padding}" y="#{cfg.meta_y}" font-family="Arial, Helvetica, Liberation Sans, DejaVu Sans, Ubuntu, sans-serif" font-size="#{cfg.meta_size}" font-weight="bold" fill="#38BDF8">#{escape(line2)}</text>)
      else
        ""
      end

    """
    <svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="#{cfg.w}" height="#{cfg.h}" viewBox="0 0 #{cfg.w} #{cfg.h}">
      <defs>
        <linearGradient id="grad" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" stop-color="#{c1}"/>
          <stop offset="100%" stop-color="#{c2}"/>
        </linearGradient>
      </defs>
      <g id="#{grad_id}">
        <rect width="#{cfg.w}" height="#{cfg.h}" fill="url(#grad)"/>
        <text x="#{cfg.padding}" y="#{cfg.logo_y + div(cfg.logo_h, 2) + 8}" font-family="Arial, Helvetica, Liberation Sans, DejaVu Sans, Ubuntu, sans-serif" font-size="#{cfg.meta_size}" font-weight="bold" fill="#93C5FD" letter-spacing="2">#{escape(eyebrow)}</text>
        #{logo_tag}
        <text font-family="Arial, Helvetica, Liberation Sans, DejaVu Sans, Ubuntu, sans-serif" font-size="#{font_size}" font-weight="bold" fill="white">#{render_tspans(lines, cfg.padding, first_y, line_height)}</text>
        <line x1="#{cfg.padding}" y1="#{cfg.separator_y}" x2="#{cfg.separator_x2}" y2="#{cfg.separator_y}" stroke="white" stroke-opacity="0.45" stroke-width="2"/>
        <text x="#{cfg.padding}" y="#{cfg.date_y}" font-family="Arial, Helvetica, Liberation Sans, DejaVu Sans, Ubuntu, sans-serif" font-size="#{cfg.date_size}" fill="white" fill-opacity="0.9">#{escape(line1)}</text>
        #{line2_tag}
        #{featured_tag}
      </g>
    </svg>
    """
  end

  def parse_headers(md_file) do
    content = File.read!(md_file)
    [header_block | _] = String.split(content, ~r/\r?\n\r?\n/, parts: 2)

    header_block
    |> String.split(~r/\r?\n/, trim: true)
    |> Enum.reduce(%{}, fn line, acc ->
      case String.split(line, ":", parts: 2) do
        [k, v] -> Map.put(acc, String.trim(k), String.trim(v))
        _ -> acc
      end
    end)
  end
end

root_dir = Path.expand("..", __DIR__)
assets_dir = Path.join(root_dir, "assets")
logos_dir = Path.join(assets_dir, "logos")
og_dir = Path.join(assets_dir, "og")
x_dir = Path.join(assets_dir, "x")

File.mkdir_p!(Path.join(og_dir, "projects"))
File.mkdir_p!(Path.join(og_dir, "blog"))
File.mkdir_p!(Path.join(x_dir, "projects"))
File.mkdir_p!(Path.join(x_dir, "blog"))

resvg_opts = [
  resources_dir: "/tmp",
  font_family: "DejaVu Sans",
  sans_serif_family: "DejaVu Sans"
]

render_pair = fn card, rel_path ->
  og_svg = Projects.OgImage.generate_og(card, logos_dir)
  {:ok, og_png} = Resvg.svg_string_to_png_buffer(og_svg, resvg_opts)
  File.write!(Path.join(og_dir, rel_path), og_png)

  x_svg = Projects.OgImage.generate_x(card, logos_dir)
  {:ok, x_png} = Resvg.svg_string_to_png_buffer(x_svg, resvg_opts)
  File.write!(Path.join(x_dir, rel_path), x_png)
end

# 1. Default site card
render_pair.(
  %{
    id: "altenwald-projects",
    eyebrow: "ALTENWALD OPEN SOURCE",
    title: "Elixir, Erlang, Gleam & Go Libraries",
    line1: "projects.altenwald.com",
    line2: "Zero-dependency BEAM tools, apps & ecosystems",
    logo: "altenwald_icon.png"
  },
  "default.png"
)

# 2. Project cards
projects = Path.wildcard(Path.join([root_dir, "projects", "*.md"]))

Enum.each(projects, fn file ->
  p = Projects.OgImage.parse_headers(file)
  id = p["id"] || Path.basename(file, ".md")
  lang = String.upcase(p["language"] || "BEAM")

  render_pair.(
    %{
      id: id,
      eyebrow: "ALTENWALD PROJECTS · #{lang}",
      title: "#{p["title"]} — #{p["tagline"]}",
      line1: "v#{p["version"]}  ·  #{p["license"]}  ·  #{p["released"] || ""}",
      line2: "projects.altenwald.com/projects/#{id}/",
      logo: p["logo"]
    },
    "projects/#{id}.png"
  )
end)

# 3. Local blog post cards
posts =
  Path.wildcard(Path.join([root_dir, "posts", "*.md"]))
  |> Enum.reject(&String.starts_with?(Path.basename(&1), "ext-"))

Enum.each(posts, fn file ->
  post = Projects.OgImage.parse_headers(file)
  id = post["id"] || Path.basename(file, ".md")

  render_pair.(
    %{
      id: id,
      eyebrow: "ALTENWALD PROJECTS BLOG",
      title: post["title"] || id,
      line1: "#{post["date"]}  ·  #{post["author"]}",
      line2: "projects.altenwald.com/blog/#{id}/",
      logo: post["logo"] || "altenwald_icon.png"
    },
    "blog/#{id}.png"
  )
end)

IO.puts("Generated OG & X cards: 1 default, #{length(projects)} projects, #{length(posts)} local posts.")
