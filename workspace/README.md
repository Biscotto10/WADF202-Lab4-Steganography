# Linux workspace archive

Put the archive of my Kali working folder here:

```
workspace/WADF202_Lab4_Workspace.zip
```

The archive is a zip of `~/WADF202-Lab4` and contains the folders evidence/ and partA to partG: the carrier image copies, `secret.txt`, `tower_stego_lab4.bmp`, the extracted files, every hash file, both wordlists (`lab4_wordlist.txt` and `my_wordlist.txt`), the StegSeek results, and the Part G files (`Brisco_Fokemg_hidden_note.txt`, `my_stego_image.bmp`, its extracted copy).

Not included on purpose: nothing large needs to be excluded here, the whole lab folder is only a few BMP images (about 9 MB each) and short text files. If the zip stays under 100 MB, include everything from `~/WADF202-Lab4`.

How the archive was made:

```
cd ~
zip -r WADF202_Lab4_Workspace.zip WADF202-Lab4
sha256sum WADF202_Lab4_Workspace.zip > WADF202_Lab4_Workspace.zip.sha256
```
