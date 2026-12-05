# Solo CMS

A small, opinionated content management system built with Ruby on Rails 8. It
publishes a public blog with standalone pages and ships with a clean admin area
for writing, organising and publishing content.

## Features

- **Posts** with rich text (Action Text / Trix), excerpts, categories, tags,
  drafts, scheduled publishing and reading-time estimates.
- **Pages** for standalone content such as About or Contact.
- **Categories and tags** with public archive pages.
- **Admin area** at `/admin` with a dashboard, CRUD for all content, and
  one-click publish/unpublish.
- **Authentication** using the Rails 8 authentication generator (bcrypt,
  database-backed sessions, password reset, login rate limiting).
- **Tailwind CSS** for a responsive public site and admin UI.
- **Draft safety** — unpublished content returns 404 on the public site.
- **Seed data** so you can explore a working site immediately.

## Stack

| Concern        | Choice                                  |
| -------------- | --------------------------------------- |
| Framework      | Rails 8.1                               |
| Database       | SQLite (development, test, production)  |
| Assets         | Propshaft + importmap + Tailwind CSS 4  |
| Rich text      | Action Text (Trix) + Active Storage     |
| Background     | Solid Queue / Solid Cache / Solid Cable |
| Authentication | Rails 8 built-in (`has_secure_password`) |

## Getting started

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/dev
```

`bin/dev` runs the Rails server and the Tailwind watcher together. Open
<http://localhost:3000> for the public site and <http://localhost:3000/admin>
for the admin area.

### Seed credentials

The seed script creates an admin account:

- **Email:** `admin@example.com`
- **Password:** `password123`

Override these before seeding with `ADMIN_EMAIL` and `ADMIN_PASSWORD`
environment variables. Seeds are idempotent, so `bin/rails db:seed` is safe to
run again.

## Using the CMS

### 1. Sign in

Go to <http://localhost:3000/session/new> and sign in with the seeded admin
account. If you lose the password, use `/passwords/new` to request a reset link
(printed to the development log by default).

### 2. Set up categories and tags first

- **Categories** are required for every post and power the public category
  archives. Create a few under **Admin → Categories**.
- **Tags** are optional and can be attached to any post from the post form.
  Create them under **Admin → Tags**.

A category cannot be deleted while it still has posts; move or delete those
posts first.

### 3. Write and publish a post

Go to **Admin → Posts → New post** and fill in:

| Field         | Notes                                                        |
| ------------- | ------------------------------------------------------------ |
| Title         | Required. Used to generate the slug when the slug is blank.  |
| Slug          | Optional. Leave blank to generate one from the title.        |
| Excerpt       | Short summary shown in post listings and at the top of a post. |
| Content       | Rich text via the Trix editor; supports images and embeds.    |
| Category      | Required.                                                     |
| Tags          | Optional; tick any number.                                   |
| Publish date  | Leave blank to keep the post as a draft. Set a past date to publish, or a future date to schedule it. |

Save the post. From the post screen you can:

- **Publish now** — set the publish date to the current time.
- **Move to drafts** — clear the publish date and hide the post again.
- **View on site** — open the public page (published posts only).

Posts without a publish date, or with a future publish date, are drafts and
return 404 on the public site.

### 4. Write a page

Go to **Admin → Pages → New page**. Pages behave like posts but have no
category, tags or author. Use them for content such as About, Contact, Privacy
or Terms. Leave the publish date blank to keep a page hidden.

### 5. Manage the public site

Published pages appear automatically in the public navigation. The home page
shows the most recent published post as a featured post, followed by the rest of
the published posts, and category filters.

## Reusing Solo CMS in another project

**Current status:** this repository is a standalone Rails application, not a
Rails engine or published gem. Today the way to reuse it is to clone or copy it
for each site.

There are two sensible paths depending on how many sites you plan to run.

### Option A — Clone the app for each project (works today)

Use this when you have one or two sites and are happy to pull in updates
manually.

```bash
git clone <this-repository> my-new-site
cd my-new-site
rm -rf .git && git init

bundle install
bin/rails db:prepare
ADMIN_EMAIL=admin@your-domain.test ADMIN_PASSWORD='a-strong-password' bin/rails db:seed
bin/dev
```

Then customise the copy:

1. Update `config/application.rb` if you want a different application module
   name (the current one is `SoloCms`).
2. Update `config/database.yml` and `config/deploy.yml` for the new site.
3. Replace the demo content in `db/seeds.rb` with your own categories, tags,
   pages and posts — or delete the demo posts after seeding.
4. Update the site name and footer in
   `app/views/layouts/application.html.erb` and `app/views/layouts/admin.html.erb`.
5. Point the Git remote at the new project and make your first commit.

This keeps the CMS simple to read and change, but every project gets its own
copy. Improvements made in one copy must be ported to the others.

### Option B — Extract a mountable Rails engine (recommended for multiple sites)

A mountable engine is the right choice if you expect to run several sites or
want to upgrade the CMS once and have every site pick up the change. The engine
would be packaged as a gem, added to a host app through the `Gemfile`, and
mounted in the host app's routes.

The target workflow in a host app would look roughly like this:

```ruby
# Gemfile
gem "solo_cms" # published gem, or path/git source while developing
```

```ruby
# config/routes.rb
mount SoloCms::Engine => "/cms"
```

```bash
bin/rails solo_cms:install:migrations
bin/rails db:migrate
bin/rails solo_cms:install   # seeds the first admin and prints setup notes
```

Converting this app into an engine is a real refactor, not a rename. The work
involves:

- Creating the gem skeleton (`solo_cms.gemspec`, `lib/solo_cms.rb`,
  `lib/solo_cms/engine.rb`).
- Namespacing models, controllers, views and routes under `SoloCms` (for
  example `SoloCms::Post`, `SoloCms::Admin::PostsController`).
- Deciding how authentication integrates with the host app (engine-owned
  `SoloCms::User`/`SoloCms::Session`, or host-owned users with an author
  association).
- Shipping migrations and an install generator so host apps can copy/run them.
- Making Tailwind scan engine views (`@source`/content paths) or shipping
  precompiled engine CSS.
- Ensuring Action Text and Active Storage migrations/assets are installed in the
  host app.
- Adding a dummy host application for the engine's own test suite.
- Versioning and releasing the gem.

Until that extraction is done, use **Option A**. If you want, the next step can
be to perform the engine extraction in this repository and add a dummy host app
plus install generator.

### Which option should I choose?

| Situation                              | Recommendation              |
| -------------------------------------- | --------------------------- |
| One site, or heavily customised site   | Option A: clone the app     |
| Several sites sharing the same CMS     | Option B: mountable engine  |
| Experimental prototypes                | Option A: clone the app     |
| Long-term product with versioned upgrades | Option B: mountable engine |

## Routes

| Path                    | Description                              |
| ----------------------- | ---------------------------------------- |
| `/`                     | Published posts (home)                   |
| `/posts/:slug`          | A published post                         |
| `/pages/:slug`          | A published page                         |
| `/categories/:slug`     | Posts in a category                      |
| `/tags/:slug`           | Posts with a tag                         |
| `/session/new`          | Sign in                                  |
| `/passwords/new`        | Request a password reset                 |
| `/admin`                | Dashboard (requires authentication)      |
| `/admin/posts`          | Manage posts                             |
| `/admin/pages`          | Manage pages                             |
| `/admin/categories`     | Manage categories                        |
| `/admin/tags`           | Manage tags                              |

## Content model

- `User` — admin author; has many posts and sessions.
- `Post` — title, slug, excerpt, rich-text body, publish date, author and
  category; has many tags through `PostTag`.
- `Page` — title, slug, rich-text body and publish date.
- `Category` — name and slug; cannot be deleted while it has posts.
- `Tag` — name and slug; join records are removed when a tag is deleted.

Slugs are generated from titles/names when left blank and are used in public
URLs. Admin URLs use slugs too.

## Testing and quality

```bash
bin/rails test          # model and integration tests
bin/rubocop             # RuboCop (rails-omakase)
bin/brakeman            # security scan
bin/rails zeitwerk:check
bin/rails tailwindcss:build
```

The test suite covers slug generation, publishing scopes, draft visibility,
authentication gating and admin CRUD for posts and taxonomy.

## Deployment

The app uses SQLite with Solid Queue/Cache/Cable in production and is ready for
the generated Kamal setup (`config/deploy.yml`). Build assets before deploying:

```bash
bin/rails tailwindcss:build
bin/rails assets:precompile
```

Set a strong `ADMIN_PASSWORD` when seeding production, and configure the
database/storage volumes as described in `config/deploy.yml`.
