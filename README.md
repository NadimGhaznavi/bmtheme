# bmtheme

The Bear & Moose Jekyll theme for documentation and multilingual blogs. The wide
`single` layout puts the author beside the article on desktop and below it
on phones. The project supplies the logo, Markdown and author details.

## Use on GitHub Pages

Replace the project's `remote_theme` setting
with the one below. Remove `minimal_mistakes_skin`. Keep the project's
existing Pages workflow, URL, base path and metadata.

```yaml
remote_theme: NadimGhaznavi/bmtheme
defaults:
  - scope:
      path: ""
      type: pages
    values:
      layout: single
```

- Set `title`, `subtitle`, `description` and `logo` in the project configuration.
  Use a site-relative logo path such as `/pages/images/project.png`.
- The sidebar reads `author.name`, `bio`, `location`, `email` and `links`
  (each link has a `label` and a `url`).
- Set each page's front matter `title`. A title matching the project name
  appears only once on screen. Start Markdown sections at H2.
- Add `{: .btn}` after a Markdown link for an orange outline.
  Use `relative_url` for image paths. On Jekyll 4, `{% link %}` already
  includes the base path. Adding `site.baseurl` again doubles it.
- With `multilingual.enabled`, pages sharing a `translation_key` link to
  each other using `lang` and `language_name`. Localized profiles and home
  paths come from `author.translations.<lang>`.

## Multilingual blogs

Keep documentation on `single`. Add a second entry under the existing
`defaults` in `_config.yml` for English posts.

```yaml
  - scope:
      path: ""
      type: posts
    values:
      layout: article
      lang: en
      language_name: English
```

Set a unique `translation_key` on each original and reuse it on its
translations. Explicit layout choices in front matter take precedence over
defaults. A translation can be a Markdown page anywhere in the site.

```yaml
---
layout: article
title: Primera nieve
date: 2025-12-22
lang: es
language_name: Español
translation_key: snow
permalink: /es/nieve/
tags: [Field Notes]
categories: [journal]
---
```

- Create an `index.html` with `layout: home` for each language. The title
  is optional. Give each home its own `lang`, the same `translation_key`
  and the corresponding `author.translations.<lang>.home` path. Enable
  `multilingual.enabled` for the switcher. Labels and dates support
  `en`, `es`, `de`, `uk` and `zh-CN`, with English as the fallback.
- Home and archives list posts and dated `article` pages in the current
  language. `hidden: true` removes a public entry from theme lists and the
  switcher. Use `published: false` to withhold publication. When Jekyll
  provides a paginator, home filters its supplied slice. The standard
  `jekyll-paginate` plugin paginates posts only. Translated page indexes
  without a paginator show the complete list.
- Create one page each with `layout: tags` and `layout: categories` per
  language. Set their titles, languages and desired permalinks. Use the
  same canonical tags and categories across translations. Supply arrays
  for `tags` and `categories`, or a single `category`. Use terms with distinct
  Jekyll slugs within each archive. Display labels come from
  [the taxonomy dictionary](_example/_data/taxonomy_translations.yml).
- Set `last_modified_at` for an update date, `excerpt` for a custom preview,
  `share: true` for email sharing or `related: true` for up to three other
  articles with a shared tag. Set `toc: true` to list H2 and H3 headings
  with IDs on articles or documentation pages using JavaScript.
- For navigation, set `masthead.<lang>` to a list of `title` and `url`
  pairs or use `_data/navigation.yml` with a `main` list. Enable
  `jekyll-feed` in `plugins` or point `feed.path` at an existing Atom feed.

### Check the example

With Jekyll, jekyll-feed and jekyll-paginate available, run
`scripts/check-blog.sh`. It builds [the example](_example/) in a temporary
directory with and without pagination. For a local browser check, run

```sh
preview=$(mktemp -d)
cp -R _example/. _includes _layouts assets "$preview/"
(cd "$preview" && jekyll serve)
```

Open `/notes/` and `/notes/es/` on the preview server at desktop and phone
widths. The English list has two December articles and one November article,
with one full-width divider per month. Open First snow in either language,
switch there and back, then follow Field Notes and journal. Each section
should list three English articles or one Spanish article. The October post
should be absent. Check that `/notes/guide.html` has no article controls.

## MyCount

The theme bundles `assets/js/mycount.js` and loads it once per page when
both settings are nonblank. Keep these settings in the consuming project's
`_config.yml`, using its repository name as the site identifier.

```yaml
mycount:
  endpoint: "https://count.osoyalce.com/count"
  site: "your-repository-name"
```

Omit the block for an offline preview.

## Sources

The landscape is the unchanged BMForge graphics master from
`bmforge-graphics/assets/bear-and-moose/background.png`. The page uses its
top and bottom edges. The counter comes from `mycount/client/mycount.js`.
