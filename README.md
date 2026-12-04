# CV

Current compiled CV:

- [cv.pdf](./cv.pdf)

Source:

- [cv.tex](./cv.tex)

## Build

```sh
./build.sh
```

Builds `cv.pdf` with pdflatex and copies it to the website
(`~/Documents/PersonalWebsite/public/jakub-wisniewski-cv.pdf`) and to
`~/Documents/dokumenty/Jakub_Wisniewski_CV.pdf`. If the CV in `dokumenty`
changed, the old one is moved to `dokumenty/OLD CV/` first, named by month.
`./build.sh --no-copy` only builds.
