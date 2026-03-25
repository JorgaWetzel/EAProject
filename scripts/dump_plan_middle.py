from pathlib import Path
text = Path('C:/EAProject/PLAN.md').read_text(encoding='utf-8')
start = text.index('- [ ] Confirm the short-arm variant run actually loads')
end = text.index('### Letzte Erkenntnis')
print(repr(text[start:end].encode('unicode_escape')))
