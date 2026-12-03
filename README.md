# CalicoWay website (static)

Static rebuild of www.calicoway.com with [Astro](https://astro.build). It replaces the old ASP.NET MVC site, which lives in the separate `CalicoWay` repo for reference.

No server or database. Every page is pre-rendered HTML with near-zero JavaScript.

## Develop

```bash
npm install
npm run dev       # http://localhost:4321
npm run build     # outputs static files to dist/
npm run preview   # serve dist/ locally
```

Business details (address, email, hours) and the list of services live in `src/site.ts`. Edit them there and every page, the footer and the structured data update.

## Contact form

The form posts to `public/contact.ashx`, a small C# handler that runs on MochaHost's IIS server and emails each message to info@calicoway.com through the mail.calicoway.com mailbox. It checks the fields, drops bot submissions (hidden honeypot field), limits each visitor to 5 messages per 15 minutes, and sets Reply-To to the visitor so you can answer with one click.

The mailbox password is **not** in the code:

1. Copy `mail.config.example` to `mail.config`, and put in the mailbox password.
2. Upload `mail.config` to the site root on MochaHost (next to `web.config`). It is in `.gitignore`, so it never goes into git, and IIS refuses to serve `.config` files.

The form only works on the real server. With `npm run dev` it shows the error message, because there is no IIS locally.

## Deploy to MochaHost (Windows / Plesk)

1. `npm run build`
2. Upload **the contents of** `dist/` to the site root (`httpdocs`) with Plesk File Manager, FTP or Web Deploy. Replace the old MVC site's files: back them up first, then remove them.
3. Upload `mail.config` (see above) to the same folder.
4. In Plesk, make sure:
   - **ASP.NET support** is on (4.x), so `contact.ashx` runs.
   - **SSL/TLS** has a certificate for calicoway.com and www.calicoway.com (Let's Encrypt is free). `web.config` redirects everything to `https://www.calicoway.com`.
5. Send a test message from the Contact page.

`web.config` (in `public/`, copied into `dist/` on build) handles:

- Clean URLs: `/about` serves `about.html`, and `/about.html` redirects to `/about`.
- 301 redirects from the old MVC URLs (`/Home/About` and the like) to the new pages.
- The custom 404 page, caching, `.webp`/`.woff2` types, and basic security headers.

## SEO included

- Unique `<title>` and meta description on every page
- Canonical URLs, Open Graph and Twitter card tags, and a social share image (`public/og-image.png`)
- JSON-LD structured data: `ProfessionalService` (local business with address, email and hours), `WebSite`, `BreadcrumbList`, `Service` and `ContactPage`
- `sitemap-index.xml` (auto-generated) and `robots.txt`
- Semantic HTML, one `h1` per page, accessible navigation, and a `noindex` 404 page
- Lighthouse: 100 for Performance, Accessibility, Best Practices and SEO

After launch, add the site in Google Search Console and Bing Webmaster Tools and submit `https://www.calicoway.com/sitemap-index.xml`. Claim or update the Google Business Profile with the same name and address as the site.
