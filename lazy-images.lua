-- Зургийг уншигч ойртоход нь ачаална. Хэмжээг нь урьдчилан бичдэг тул ачаалах үед текст үсрэхгүй.
local function png_size(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local h = f:read(24)
  f:close()
  if not h or #h < 24 or h:sub(2, 4) ~= "PNG" then return nil end
  return string.unpack(">I4I4", h, 17)
end

function Image(img)
  if not quarto.doc.is_format("html") or img.classes:includes("cover-img") then return nil end
  local a = img.attributes
  a.loading = "lazy"
  local w, h = png_size(img.src)
  if not w or a.height then return img end
  if not a.width then
    a.width, a.height = tostring(w), tostring(h)
  else
    local px = a.width:match("^(%d+)$") or a.width:match("^(%d+)px$")
    if px then
      a.width, a.height = px, tostring(math.floor(px * h / w + 0.5))
    else -- хувиар өгсөн өргөн (width=60%)
      a.style = (a.style and a.style .. ";" or "") .. "aspect-ratio:" .. w .. "/" .. h
    end
  end
  return img
end
