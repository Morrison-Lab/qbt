
<!-- README.md is generated from README.Rmd. Please edit that file -->

# qbt (<u>Q</u>uarto <u>B</u>ook <u>T</u>emplate)

<!-- badges: start -->
<!-- badges: end -->

A template repository for creating books with [Quarto](https://quarto.org/).
This template provides everything you need to quickly start writing your own book.

## Features

- 📚 **Book-ready structure** with sample chapters and references
- 🎨 **Customizable themes** supporting light and dark modes
- 🚀 **Automatic deployment** to GitHub Pages via GitHub Actions
- 🔗 **Automated link checking** to ensure all URLs are reachable
- 📄 **Multiple output formats** including HTML, PDF, EPUB, and DOCX
- 📑 **Bibliography support** with BibTeX integration
- 🔢 **Automatic numbering** of sections and cross-references
- 💅 **Custom CSS** for styling your book
- 🔖 **Code language labels** on every code block in HTML output (via the `d-morrison/code-language-labels` extension)
- 🔍 **PR Preview** with change highlighting for pull requests
- ✅ **Automated checks** including spell checking and linting
- 🤖 **GitHub Copilot integration** with custom setup steps

## Quick Start

### Using this template

1.  Click the "Use this template" button at the top of this repository
2.  Name your new repository and create it
3.  Clone your new repository to your local machine

``` bash
git clone https://github.com/YOUR-USERNAME/YOUR-REPO.git
cd YOUR-REPO
```

### Prerequisites

You need to have [Quarto](https://quarto.org/) installed.
Download it from [quarto.org/docs/get-started](https://quarto.org/docs/get-started/).

To verify Quarto is installed:

``` bash
quarto --version
```

### Customize your book

1.  **Edit `_quarto.yml`** to update:

    - Book title and author
    - Repository URL
    - Chapter list
    - Theme and styling options

2.  **Modify `index.qmd`** to create your book's homepage/introduction

3.  **Edit or create chapters** (`.qmd` files):

    - Modify `chapter1.qmd` and `chapter2.qmd` as needed
    - Create new chapters and add them to the `chapters` list in `_quarto.yml`

4.  **Add references** to `references.bib` in BibTeX format

5.  **Customize styling** in `styles.css`

## Building the book

### Local preview

To preview your book with live reload during development:

``` bash
quarto preview
```

This will open your book in a web browser and automatically refresh when you make changes.

### Render the book

To render the complete book:

``` bash
quarto render
```

The output will be generated in the `docs/` directory.

## Publishing to GitHub Pages

This template includes a GitHub Actions workflow (`.github/workflows/publish.yml`) that automatically builds and publishes your book to GitHub Pages when you push to the main branch.

### Setup steps:

1.  **Enable GitHub Pages** in your repository:

    - Go to Settings → Pages
    - Under "Build and deployment", set Source to "GitHub Actions"

2.  **Apply branch rulesets** (requires admin access):

    ``` bash
    .github/scripts/apply-rulesets.sh
    ```

    This protects `main` against direct pushes / force-pushes / deletion,
    requires a PR to merge, and gates the merge on the configured CI checks
    (`check / link-checker`, `Spellcheck`, `check / check-chars` and
    `build-deploy`).
    A PR is required but **zero approvals** are needed, so authors can
    self-merge.
    Raise `required_approving_review_count` in `.github/rulesets/main.json` to
    require approvals.
    See `.github/rulesets/README.md` for details.

3.  **Push to main branch**:

    ``` bash
    git add .
    git commit -m "Initial book setup"
    git push origin main
    ```

4.  **Wait for the workflow** to complete (check the Actions tab)

5.  **Access your book** at: `https://YOUR-USERNAME.github.io/YOUR-REPO/`

## GitHub Actions Workflows

This template includes several automated workflows to enhance your development experience:

### 🚀 Publish Workflow (`publish.yml`)

Automatically builds and deploys your book to GitHub Pages when you push to the main branch.

**Triggers:** Push to main branch, manual dispatch

### 🔍 PR Preview Workflow (`preview.yml`)

Creates a preview deployment for pull requests with:

- Change detection and highlighting
- DOCX files with tracked changes
- Visual indicators for modified chapters
- Banner showing what changed in the PR
- Every format `_quarto.yml` declares (HTML, PDF, EPUB and Word) is built in every preview

**Triggers:** PR opened, reopened, synchronized, closed, labeled, or unlabeled

**Labels:**

- Add `no-preview-highlights` label to disable change highlighting if it's glitchy

The workflow is built from the shared workflows in [`Morrison-Lab/gha`](https://github.com/Morrison-Lab/gha): `preview.yml` builds the preview, and `preview-deploy.yml` publishes it.
The book has no Quarto freeze cache, so the `clear freezer` label has no effect here.
Set `execute: freeze: auto` in `_quarto.yml` and `freeze-cache: true` in `publish.yml` to use one.

### ✅ Spell Check Workflow (`check-spelling.yaml`)

Runs automated spell checking on pushes and pull requests to maintain content quality.

**Triggers:** Push to main, pull requests

### 📋 Lint Project Workflow (`lint-project.yaml`)

Checks R code style and quality using the lintr package.

**Triggers:** Push to main/master, pull requests

**Note:** Only runs if your project contains R code.

### 🔎 Lint Changed Files Workflow (`lint-changed-files.yaml`)

Lints only the R files a pull request changed, so a PR is flagged for lint it introduces rather than for lint that was already in the repo.

**Triggers:** Pull requests

**Note:** Complements `lint-project.yaml` rather than replacing it.
Whole-repo lint is what catches a file nobody has touched since `lintr` was added, so keep both.
Like `lint-project.yaml`, this only reports anything if your project contains R code, including R chunks inside `.qmd` chapters.

### 🚦 Annotation Gate (`annotation-gate.yml`)

When any workflow on a commit finishes, re-checks the latest run of every workflow on that commit and posts one `annotation-gate` check run.
That check fails on error, warning or notice annotations even when the job that wrote them passed.

**Triggers:** Completion of any workflow run, manual dispatch

### 🧩 Check Merge Drops Workflow (`check-merge-drops.yml`)

Fails when a merge commit silently dropped content: lines either side added since the merge base that appear nowhere in the merged tree.
That is the sign of a conflict resolved by keeping one side of a whole file.

**Triggers:** Push to main, pull requests, manual dispatch

### 🪪 Check Template Identity Workflow (`check-template-identity.yml`)

Fails in a repository made from this template while its files still hold the template's repository URL, title, package name, or placeholder author.
It reads `_quarto.yml`, `DESCRIPTION`, and `index.qmd`, and the agent instruction files for everything but the URL.
In this repository it passes.

**Triggers:** Push to main, pull requests, manual dispatch

### 🤖 Copilot Setup Steps (`copilot-setup-steps.yml`)

Configures the GitHub Copilot coding agent's environment with Quarto and TinyTeX.

**Triggers:** Workflow dispatch, changes to the setup file

### ✅ Check Quarto Book Workflow (`check-quarto-book.yml`)

Runs the gha standard check suite for Quarto books in one job:
junk files, committed secrets, non-standard characters, typos, YAML, workflow (actionlint and zizmor) and Markdown linting, orphaned images, typed code output, informal definitions, and bibliography DOIs.
Its `.qmd` lint is off, because that lint's 80-column line limit contradicts semantic line breaks.
Four checks keep their own workflows, because the suite cannot pass the options they use:
`check-links.yml`, `check-quarto-links.yml`, `check-new-line-breaks.yml` and `check-ai-tells.yml`.
See the [gha documentation](https://github.com/Morrison-Lab/gha#readme) for the inputs that turn each check off or tune it.

**Triggers:** Push to main, pull requests, manual dispatch

## Project Structure

    .
    ├── _quarto.yml              # Main configuration file
    ├── index.qmd                # Book homepage/introduction
    ├── chapter1.qmd             # Sample chapter 1
    ├── chapter2.qmd             # Sample chapter 2
    ├── references.qmd           # References page
    ├── references.bib           # BibTeX bibliography
    ├── styles.css               # Custom CSS styles
    ├── lychee.toml              # Link checker configuration
    ├── .gitignore              # Git ignore file
    ├── LICENSE                  # CC0 1.0 Universal License
    ├── README.md               # This file
    └── .github/
        ├── scripts/             # Scripts for workflows
        │   ├── add-docx-link.py
        │   └── check-bibliography-dois.R
        └── workflows/           # GitHub Actions workflows
            ├── publish.yml      # Build and deploy to GitHub Pages
            ├── preview.yml      # Build the PR preview with change highlighting
            ├── check-spelling.yaml  # Spell checking
            ├── lint-project.yaml    # R code linting
            ├── copilot-setup-steps.yml  # GitHub Copilot setup
            ├── check-links.yml  # URL reachability checker workflow
            └── check-quarto-book.yml  # Standard check suite

## Automated Workflows

This template includes two GitHub Actions workflows:

### Publishing Workflow (`publish.yml`)

Automatically builds and deploys your book to GitHub Pages when you push to the main branch.

### Link Checker Workflow (`check-links.yml`)

Automatically checks that all URLs in your book are reachable:

- **Runs on**: Push to main, pull requests, weekly schedule (Mondays at 9:00 UTC), and manual trigger
- **Checks**: All links in `.qmd`, `.md`, and `.html` files
- **Reports**: Workflow fails if broken links are detected.
  Check the workflow logs for details on which links are broken.
- **Configuration**: Customize behavior in `lychee.toml`
- **Manual override**: Add the `links checked by hand` label to a PR to skip the automated link check

To manually trigger the link checker:

1.  Go to the Actions tab in your repository
2.  Select "Check Links" workflow
3.  Click "Run workflow"

## Writing Content

Quarto uses markdown with extensions. Here are some quick tips:

### Headings

``` markdown
# Chapter Title
## Section
### Subsection
```

### Code blocks

```` markdown
```python
print("Hello, World!")
```
````

### Math equations

``` markdown
Inline: $E = mc^2$

Display:
$$
\int_{-\infty}^{\infty} e^{-x^2} dx = \sqrt{\pi}
$$
```

### Citations

Reference a citation: `@citationkey`

### Cross-references

Reference figures, tables, and sections using labels:

``` markdown
See @fig-example for details.
```

For more details, see the [Quarto documentation](https://quarto.org/docs/guide/).

## Customization

### Changing themes

Edit the `format.html.theme` section in `_quarto.yml`:

``` yaml
format:
  html:
    theme:
      light: cosmo  # Try: cosmo, flatly, litera, minty, etc.
      dark: darkly  # Try: darkly, cyborg, slate, superhero, etc.
```

### Adding chapters

1.  Create a new `.qmd` file (e.g., `chapter3.qmd`)
2.  Add it to the `chapters` list in `_quarto.yml`:

``` yaml
book:
  chapters:
    - index.qmd
    - chapter1.qmd
    - chapter2.qmd
    - chapter3.qmd  # Your new chapter
    - references.qmd
```

### Custom CSS

Add your custom styles to `styles.css`.
These will override the default theme styles.

### Speeding up renders for a large book

This template deliberately ships no render cache.
Its own sample book renders in about four minutes, so there is nothing here to gain, and the caching options carry a correctness hazard better judged against a real book's structure than enabled by default.

Once your book is slow enough for the render time to be annoying, Quarto's `freeze` feature is the lever.
It caches each page's computed output and re-runs only the pages whose source changed:

``` yaml
execute:
  freeze: auto
```

Before enabling it, know what `freeze` does not track.
It hashes a page's own source file, and nothing that page pulls in.
Two consequences matter for a book built from this template:

- A page that pulls in another file with `{{< include >}}` is not re-rendered when only the included file changes, so the published page silently keeps its old content.
- Every page's math depends on the `macros/` submodule, and a macro definition change invalidates no page's hash at all, so editing a macro can leave the whole book rendered against the previous definitions.

So `freeze: auto` on its own trades render time for output that can be quietly wrong.
Enabling it safely means invalidating the affected pages yourself whenever a shared dependency changes.
`Morrison-Lab/qwt` does this with a script that clears the freeze entries for pages whose includes changed, and caches the `_freeze` directory between CI runs.
That is the shape to copy, rather than the bare option above.

One more thing to check first.
This template runs `pre-render.py` before every render, which regenerates `macros-pdf.tex` from `macros/macros.qmd`.
How a `pre-render` hook interacts with a freeze cache is not obvious, so confirm that a macro change still reaches the PDF output before relying on the cache.

## License

This template is released under the [CC0 1.0 Universal License](LICENSE), which means you can freely use, modify, and distribute it without any restrictions.

## Related templates

Other Quarto book templates worth comparing against this one:

- [NOAA-quarto-book](https://github.com/nmfs-opensci/NOAA-quarto-book) is a `type: book` template that also builds PDF and docx, with download links under the logo

Sibling templates from this lab, for adjacent project types rather than books:

- [qwt](https://github.com/Morrison-Lab/qwt) is the Quarto website template, for a site that is not structured as a book
- [rpt](https://github.com/Morrison-Lab/rpt) is the R package template

## Support

- [Quarto Documentation](https://quarto.org/docs/guide/)
- [Quarto Community](https://github.com/quarto-dev/quarto-cli/discussions)
- [GitHub Pages Documentation](https://docs.github.com/en/pages)

## Contributing

Feel free to open issues or submit pull requests to improve this template!
