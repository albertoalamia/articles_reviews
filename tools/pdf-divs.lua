-- PDF rendering of the review's tagged divs. HTML gets them through theme.scss; LaTeX has no CSS,
-- so the evidence tag becomes a bold label and the verdict box an indented block. No effect on HTML.
-- Also for the PDF only: links to another page of the same folder (see Link below).
local labels = {
  ["evidence-confirmed"]  = "Confirmed.",
  ["evidence-inferred"]   = "Inferred.",
  ["evidence-needs-data"] = "Needs data.",
}

-- Links between the pages of the site. Quarto turns a link to another .qmd into a link to its
-- HTML page, but only in the HTML output: in a PDF the target stays "primer.qmd" and opens
-- nothing. In LaTeX output a link to a .qmd of the same folder therefore becomes the address
-- of that page on the site (added 2026-12-19). Links with a folder in them, to another site or
-- inside the page are left alone.
local site_url = "https://reviews.telepsichiatria.org"

-- Folder of the page being rendered, relative to the project ("" for a page at the root).
local function page_folder()
  if not quarto or not quarto.doc or not quarto.project then return nil end
  local input = quarto.doc.input_file
  local project = quarto.project.directory
  if not input or not project then return nil end
  if input:sub(1, #project) ~= project then return nil end
  local relative = input:sub(#project + 2)
  local folder = relative:match("^(.*)/[^/]+$")
  return folder or ""
end

function Link(el)
  if not FORMAT:match("latex") then return nil end
  local page, anchor = el.target:match("^([%w_%-]+)%.qmd(#?[^/]*)$")
  if not page then return nil end
  local folder = page_folder()
  if folder == nil then return nil end
  if folder ~= "" then folder = folder .. "/" end
  el.target = site_url .. "/" .. folder .. page .. ".html" .. anchor
  return el
end

function Div(el)
  if not FORMAT:match("latex") then return nil end
  for cls, lab in pairs(labels) do
    if el.classes:includes(cls) then
      local label = pandoc.Strong({ pandoc.Str(lab) })
      local first = el.content[1]
      if first and first.t == "Para" then
        first.content:insert(1, pandoc.Space())
        first.content:insert(1, label)
      else
        el.content:insert(1, pandoc.Para({ label }))
      end
      el.classes = pandoc.List({})
      return { pandoc.RawBlock("latex", "\\begin{quote}\\small"), el, pandoc.RawBlock("latex", "\\end{quote}") }
    end
  end
  if el.classes:includes("verdict") then
    el.classes = pandoc.List({})
    return { pandoc.RawBlock("latex", "\\begin{quote}"), el, pandoc.RawBlock("latex", "\\end{quote}") }
  end
  return nil
end
