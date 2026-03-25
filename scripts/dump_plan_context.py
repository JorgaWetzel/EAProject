from pathlib import Path
text = Path('C:/EAProject/PLAN.md').read_text(encoding='utf-8')
idx = text.index('### Letzte Erkenntnis')
print(repr(text[idx-40:idx+20]))
