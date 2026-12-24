# Дифференциал тэгшитгэл: жишээ ба бодлогууд (Quarto ном)

А. М. Самойленко, С. А. Кривошея, Н. А. Перестюк нарын *"Дифференциальные уравнения: примеры и задачи"* (2-е изд., перераб. — М.: Высшая школа, 1989. — 383 с., ISBN 5-06-000557-7) сурах бичгийн монгол хэл дээрх бүрэн орчуулга, Quarto ном хэлбэрийн төсөл.

## Урьдчилсан шаардлага
- [Quarto](https://quarto.org/) 1.4+

## Хөрвүүлэх (Build)
```bash
quarto render
```

Гарсан HTML ном `_book` хавтаст (`_book/index.html`) үүснэ.

## PDF хувилбар
```bash
quarto render --profile pdf
```

PDF нь `_pdf/samoilenko-ode-mn.pdf` болж үүснэ. TinyTeX (`tex-gyre-math`, `hyphen-mongolian` багцтай), Times New Roman, Arial фонт шаардлагатай.

## Урьдчилан харах (Preview)
```bash
quarto preview
```
