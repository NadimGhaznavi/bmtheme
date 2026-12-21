# bmtheme

The Bear & Moose Jekyll theme for our project documentation. One wide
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
