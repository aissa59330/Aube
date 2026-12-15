-- Généré par la fenêtre Réglages du thème Aube : ne pas modifier à la main.
local dark = false
local f = io.open((os.getenv("HOME") or "") .. "/.config/aube/mode")
if f then dark = (f:read("*l") or "") == "nuit"; f:close() end
local function c(t) pcall(function() hl.config(t) end) end
c({ general = { gaps_in = 6, gaps_out = 14, border_size = 2, col = { active_border = dark and "rgba(8ea2ffff)" or "rgba(5b6ee1ff)" } } })
c({ decoration = { dim_inactive = false, dim_strength = 0.10 } })
c({ decoration = { rounding = 14, inactive_opacity = 1.00 } })
c({ decoration = { blur = { enabled = true } } })
c({ decoration = { shadow = { enabled = true } } })
c({ decoration = { blur = { xray = true, new_optimizations = true, popups = false, size = 7, passes = 2 } } })
c({ decoration = { shadow = { range = 18, render_power = 3 } } })
c({ render = { new_render_scheduling = true } })
c({ animations = { enabled = true } })
pcall(function() hl.curve("aubeBounce", { type = "spring", mass = 1, stiffness = 300, dampening = 18 }) end)
pcall(function() hl.curve("aubeSoft", { type = "spring", mass = 1, stiffness = 220, dampening = 26 }) end)
pcall(function() hl.curve("aubeGlide", { type = "spring", mass = 1, stiffness = 160, dampening = 17 }) end)
pcall(function() hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "aubeSoft" }) end)
pcall(function() hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.10, spring = "aubeBounce", style = "popin 85%" }) end)
pcall(function() hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.20, bezier = "macEase", style = "popin 80%" }) end)
pcall(function() hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.40, spring = "aubeBounce" }) end)
pcall(function() hl.animation({ leaf = "fadeDim", enabled = true, speed = 3.00, bezier = "macEase" }) end)
pcall(function() hl.animation({ leaf = "borderangle", enabled = false }) end)
pcall(function() hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" }) end)
pcall(function() hl.animation({ leaf = "fade", enabled = true, speed = 2.40, bezier = "macEase" }) end)
pcall(function() hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" }) end)
pcall(function() hl.animation({ leaf = "workspaces", enabled = true, speed = 5.50, spring = "aubeGlide", style = "slide" }) end)
pcall(function() hl.animation({ leaf = "workspacesIn", enabled = true, speed = 5.50, spring = "aubeGlide", style = "slide" }) end)
pcall(function() hl.animation({ leaf = "workspacesOut", enabled = true, speed = 5.50, spring = "aubeGlide", style = "slide" }) end)
c({ input = { kb_layout = "fr", sensitivity = 0.00 } })
c({ input = { touchpad = { natural_scroll = true, tap_to_click = true } } })
local rows = {
  fr = { "ampersand", "eacute", "quotedbl", "apostrophe", "parenleft", "minus", "egrave", "underscore", "ccedilla", "agrave" },
  be = { "ampersand", "eacute", "quotedbl", "apostrophe", "parenleft", "section", "egrave", "exclam", "ccedilla", "agrave" },
  num = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" },
}
for _, r in pairs(rows) do for _, k in ipairs(r) do
  pcall(hl.unbind, "SUPER + " .. k); pcall(hl.unbind, "SUPER + SHIFT + " .. k)
end end
local row = rows["fr"] or rows.num
for i = 1, 10 do
  hl.bind("SUPER + " .. row[i], hl.dsp.focus({ workspace = i }))
  hl.bind("SUPER + SHIFT + " .. row[i], hl.dsp.window.move({ workspace = i }))
end
