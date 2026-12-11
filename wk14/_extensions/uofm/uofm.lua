-- Level-1 headers become section dividers: maroon background and the Block M.
function Header(h)
  if h.level == 1 and not h.classes:includes("unnumbered-none") then
    h.attributes["background-color"] = "#5E0015"
    h.attributes["background-image"] = "_extensions/uofm/uofm-m.png"
    h.attributes["background-size"] = "320px auto"
    h.attributes["background-position"] = "right 70px bottom 110px"
    h.attributes["background-repeat"] = "no-repeat"
    return h
  end
end
