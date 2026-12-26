-- PDF хувилбарын хэлбэржүүлэлт (зөвхөн LaTeX гаралтад ажиллана)
if not FORMAT:match('latex') then return {} end
local raw = function(s) return pandoc.RawBlock('latex', s) end
local function wrap(d, a, b)
  table.insert(d.content, 1, raw(a))
  d.content:insert(raw(b))
  return d
end
return {{
  Div = function(d)
    if d.classes:includes('book-figure') then return wrap(d, '\\begin{bookfigure}', '\\end{bookfigure}') end
    if d.classes:includes('book-theorem') then return wrap(d, '\\begin{booktheorem}', '\\end{booktheorem}') end
    if d.classes:includes('book-example') then return wrap(d, '\\bookexamplerule', '') end
    if d.classes:includes('to-ans') and pandoc.utils.stringify(d):find('хулгана аваачихад', 1, true) then -- вэбийн заавар
      d.content = pandoc.Blocks{ pandoc.Para('Бодлогын ард байгаа «Хариу» нь тухайн бодлогын хариу руу очно. «Хариу»-гүй бодлогод эх номд хариу өгөөгүй.') }
    end
    if d.classes:includes('to-ans') then return wrap(d, '\\begingroup\\small', '\\par\\endgroup') end
    if d.classes:includes('ans') then return wrap(d, '\\begingroup\\raggedright', '\\par\\endgroup') end
  end,
  -- дэлгэцийн px өргөнийг цаасанд тааруулна
  Image = function(i)
    local px = tonumber((i.attributes.width or ''):match('^(%d+)'))
    if px then i.attributes.width = string.format('%.2fin', math.min(px / 96 * 0.8, 6.3)) end
    return i
  end,
  -- дугаартай томьёоны id: бүлэг хаалтгүй бичвэл дараагийн мөр илүү зайгүй эхэлнэ
  Span = function(s)
    if s.identifier:match('^e[%dA]') and #s.content == 1 and s.content[1].t == 'Math' then
      return { pandoc.RawInline('latex', '\\phantomsection\\label{' .. s.identifier .. '}'), s.content[1] }
    end
  end,
  -- бутархайтай cases-ийн мөр хооронд зай нэмнэ
  Math = function(m)
    m.text = m.text:gsub('\\begin{cases}(.-)\\end{cases}', function(b)
      if b:match('\\dfrac') and not b:match('\\begin') then b = b:gsub('\\\\%s', '\\\\[6pt] ') end
      return '\\begin{cases}' .. b .. '\\end{cases}'
    end)
    if m.mathtype == 'DisplayMath' and #m.text > 215 and m.text:find('d^{n+1}', 1, true) then
      return { pandoc.RawInline('latex', '{\\footnotesize'), m, pandoc.RawInline('latex', '}') }
    end
    return m
  end,
  -- файл руу заасан холбоосыг бүлгийн id руу шилжүүлнэ
  Link = function(l)
    local f = l.target:match('([%w%-]+)%.qmd$')
    if f then
      local id = f:match('^ans%-') and f or (f == 'glossary' and 'sec-glossary') or (f == 'ch5-sec25' and 'sec25')
      if id then l.target = '#' .. id end
    end
    return l
  end,
  -- зөвхөн вэбэд хамаатай заавар
  BulletList = function(b)
    b.content = b.content:filter(function(x)
      local t = pandoc.utils.stringify(pandoc.Div(x))
      return not (t:find('хулгана аваачихад', 1, true) or t:find('Зүүн цэс', 1, true))
    end)
    return b
  end,
  Header = function(h)
    if h.level == 2 then return { raw('\\needspace{9\\baselineskip}'), h } end
    if h.level == 1 then
      return { h, raw('\\InsertMark{bookch}{' .. pandoc.utils.stringify(h) .. '}') }
    end
  end
}}
