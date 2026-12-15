Drop these two files here (download from dafont in a browser) and `git add` them:

- DS-DIGI.TTF (any case; it is installed as ds-digi.ttf)
- newyorkescapehalf.ttf  (New York Escape, the Half variant)

After a rebuild check the family names Quickshell must use:

    fc-scan --format '%{family}\n' fonts/*

If they differ from "DS-Digital" / "New York Escape Half", edit `lcdFont` / `clockFont` in services/Theme.qml.
