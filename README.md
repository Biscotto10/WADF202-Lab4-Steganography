# WADF202 Lab 4: Steganography and Hidden Data Detection

Practical lab for the WADF202 course (Practical Laboratories). I hid a controlled evidence file inside a BMP carrier image with Steghide, extracted it back with the correct password, compared the carrier and stego images by hash and by hex dump, and ran a controlled password dictionary test with StegSeek. All work was done on a Kali Linux VM and every step was documented with screenshots. The exercise was then repeated on my own hidden note and my own password (Part G).

Only the authorised lab carrier image was used, downloaded from the course's lab page. The image and the stego files are not in this repository; their sizes and hashes are, so the results can be checked.

The report is written out in full below. The same text is in `report/WADF202_Lab4_Brisco_Elias_Report.pdf`.

## Repository layout

```
README.md                 this file, full write-up with all screenshots
report/                   the same report as a PDF
commands.md               every command used, in order
screenshots/              16 screenshots, named by part (00 setup, A to G)
hashes/                   hash records for the carrier, secret file, stego images and Part G files
outputs/                  file contents and tool output typed from the screenshots
scripts/                  helper scripts (integrity check, extraction check, carrier/stego comparison, StegSeek test)
workspace/                archive of the Linux working folder (evidence/, partA to partG)
```

## Checklist against the brief

| Required evidence | Where | Status |
|---|---|---|
| Module 8 pre-lab review and environment preparation | section 2 | tool version and working directory done; **Module 8 review screenshot still missing, to add before submission** |
| Original carrier image details and hash | section 3 | done |
| secret.txt and its hash | section 4 | done |
| Steghide embedding command and resulting stego image | section 5 | done |
| Successful extraction and hash/diff verification | section 6 | done |
| Original versus stego image comparison using hashes and xxd | section 7 | done |
| StegSeek/wordlist result or documented tool failure | section 8 | done, password 1234 recovered; tool had to be installed mid-lab |
| Student-created independent steganography evidence file and extraction proof | section 9 | done, password "admin" recovered |
| Explanation of the LSB/substitution concept | sections 1 and 9.1 | done |
| Commands, errors and limitations | section 10 and `commands.md` | done |
| PDF report and evidence archive (secret file, stego image, extracted file, hash file, wordlist) | `report/` and `workspace/` | PDF done, archive to be added in `workspace/` |

## Checking the results

```
./scripts/verify_integrity.sh
./scripts/compare_carrier_stego.sh tower_original_image_for_lab.bmp tower_stego_lab4.bmp
./scripts/verify_extraction.sh secret.txt extracted/extracted_secret.txt
./scripts/stegseek_test.sh tower_stego_lab4.bmp lab4_wordlist.txt
```

---


| | |
|---|---|
| Course | WADF202 Practical Laboratories |
| Student | FOKEMG-YALIE Brisco Elias |
| Registration number | 2026/FCDF/16853 |
| Date of the practical | 23 December 2026 |
| Platform | Kali Linux virtual machine, hostname icdfa |
| Working directory | ~/WADF202-Lab4 |

## 1. Introduction

Steganography and encryption solve two different problems. Encryption makes a message unreadable to anyone without the key, but the fact that a secret is present is usually obvious: an encrypted file looks like scrambled data. Steganography instead hides the message inside an ordinary-looking carrier, such as a picture, so that the existence of the hidden data itself is concealed. Both can be used together, and Steghide does this: it encrypts the embedded file with the supplied passphrase and then hides the encrypted bytes inside the carrier.

One common insertion technique is substitution through the least significant bit (LSB). A digital image stores each pixel as a small number of bytes, usually one per colour channel. Changing only the lowest-order bit of a byte shifts its value by at most 1 out of 256, which is too small a change for the human eye to notice, but it is enough room to store a hidden bit of data. Steghide spreads the bits of the secret file across many pixels in a pattern controlled by the passphrase, rather than writing them in the first pixels in order, so the hidden data is not found by only looking at the start of the file.

This report follows the parts of the brief: preparing and preserving the carrier image (Part A), creating the secret file (Part B), embedding it with Steghide (Part C), extracting and verifying it (Part D), comparing the carrier and the stego image (Part E), a controlled password dictionary test with StegSeek (Part F), and an independent exercise with my own hidden file and password (Part G). All commands, hashes and screenshots below come from my own work on the authorised lab carrier image.

> **To be added:** a screenshot of the Module 8 lessons and study material, reviewed before the practical, is still missing from my evidence and must be added before submission (see the checklist in the README and section 10).

## 2. Environment and evidence handling

### 2.1 Tool version

Steghide 0.6.0 is installed on my Kali VM.

![steghide --version](screenshots/00_steghide_version.png)

### 2.2 Working directory

I created one folder per part of the brief under `~/WADF202-Lab4`.

![mkdir of the working folders](screenshots/00_workdir_setup.png)

### 2.3 Downloading and preserving the carrier image

The carrier image was downloaded through the browser into `~/Downloads`. That folder still held three files from the previous lab (120M.7z, Ch01InChap01.dd, J_ub_law.jpg); they were not used here.

![Downloads folder with the carrier image](screenshots/00_downloads_listing.png)

In the Downloads folder, the file manager's icon label for the carrier image wraps onto two lines and appears to start with an underscore ("_tower_original_im / age_for_lab.bmp"). Every command from this point on, starting with the copy below, uses the name `tower_original_image_for_lab.bmp` without a leading underscore, and every one of them succeeds (the copy, `file`, `sha256sum` and later Steghide all work without any "file not found" error). I treat the apparent underscore as a display artefact of the icon view rather than part of the real file name, since a real mismatch would have made the very first `cp` fail.

```
cd ~/WADF202-Lab4/evidence
cp ~/Downloads/tower_original_image_for_lab.bmp .
```

![Copy into evidence/ and a copy kept in partA](screenshots/A_01_copy_carrier_to_evidence.png)

## 3. Part A: prepare and preserve the evidence

`file` identifies the carrier as a Windows 3.x PC bitmap, 1365 x 2265 pixels, 24 bits per pixel, resolution 2834 x 2834 pixels/metre, with the pixel data starting at byte offset 54 (the standard size of a BMP header). The file is 9277494 bytes.

```
6508bebb94bd8ec0833b9f85580cda4261d89632ddc89e7f9f7093b5e653c4db  tower_original_image_for_lab.bmp
```

![File type and SHA-256 of the carrier image](screenshots/A_02_file_type_and_hash.png)

The copy kept in `evidence/` was made read-only with `chmod a-w`, so the embedding exercise in Part C could not overwrite it; `partA/` holds a working copy for Part A itself.

![chmod a-w on the preserved original](screenshots/A_03_protect_original_chmod.png)

## 4. Part B: the secret evidence file

`secret.txt` was created with my full name, a short controlled message that states this lab was done on my personal computer inside a virtual machine, and the required confirmation statement.

```
Full Name: FOKEMG-YALIE Brisco Elias
Message: This is a controlled test message created on my personal computer, inside a virtual
machine, as part of the WADF202 steganography lab.
Statement: I confirm that this file was created for the ICDFA lab.
```

```
0e885913b77e4188a76ec4c1a90f72121b547fba12fa006e02662efd4e78065f  secret.txt
```

![secret.txt content and SHA-256](screenshots/B_01_secret_txt_created_and_hashed.png)

## 5. Part C: embedding with Steghide

```
steghide embed -ef secret.txt -cf tower_original_image_for_lab.bmp -sf tower_stego_lab4.bmp -p 1234
```

Steghide reported `embedding "secret.txt" in "tower_original_image_for_lab.bmp" ... done` and `writing stego file "tower_stego_lab4.bmp" ... done`. The lab password 1234 was used here, as instructed, so the dictionary test in Part F can recover it later.

`ls -l` shows the carrier and the new stego file at exactly the same size, 9277494 bytes. This is expected for a bitmap: Steghide only swaps bits that are already present in the pixel data, it does not add or remove any bytes.

```
847e6efd8b858d069e7f126744fd0e1531f0a3d2f5d0ddf590315c6b38de9c2c  tower_stego_lab4.bmp
```

![Steghide embed command and the resulting hash](screenshots/C_01_steghide_embed_and_hash.png)

## 6. Part D: extraction and verification

```
mkdir -p extracted
steghide extract -sf tower_stego_lab4.bmp -xf extracted/extracted_secret.txt -p 1234
```

Steghide confirmed `wrote extracted data to "extracted/extracted_secret.txt"`. A `diff` between the original secret.txt and the extracted file produced no output, and both files share the same SHA-256:

```
0e885913b77e4188a76ec4c1a90f72121b547fba12fa006e02662efd4e78065f  secret.txt
0e885913b77e4188a76ec4c1a90f72121b547fba12fa006e02662efd4e78065f  extracted/extracted_secret.txt
```

So the correct password recovers the hidden file exactly, byte for byte.

![Extraction command, diff and hash comparison](screenshots/D_01_extract_and_verify.png)

## 7. Part E: comparing the carrier and the stego image

| | tower_original_image_for_lab.bmp | tower_stego_lab4.bmp |
|---|---|---|
| Size | 9277494 bytes | 9277494 bytes |
| SHA-256 | 6508bebb94bd8ec0833b9f85580cda4261d89632ddc89e7f9f7093b5e653c4db | 847e6efd8b858d069e7f126744fd0e1531f0a3d2f5d0ddf590315c6b38de9c2c |

The first 64 bytes of both files, shown by `xxd -l 64`, are identical. This makes sense: those bytes belong to the BMP header (54 bytes) and the first few pixels, and Steghide distributes the embedded bits pseudo-randomly across the whole pixel data using the passphrase as a seed, rather than writing them in order from the start of the file. The two files only start to differ further into the pixel data, at positions this 64-byte window does not reach, and the full-file SHA-256 shows that difference clearly even though the visible start of the file is untouched.

```
strings tower_stego_lab4.bmp | grep -iE "secret|password|steghide"
```

This command produced no output: none of the words "secret", "password" or "steghide", and no plaintext fragment of the hidden message, are visible as a readable string inside the stego image. The embedded content is not stored as plain text; Steghide encrypts it before hiding it.

![Sizes, hashes, xxd and strings for both images](screenshots/E_01_sizes_hashes_xxd_strings.png)

Two images can look identical to the eye and still have completely different hashes, because a cryptographic hash is built so that changing even a single bit anywhere in the file changes the whole output value (the avalanche effect). A human eye cannot perceive a one-step change out of 256 in a colour channel, but SHA-256 treats the file as an exact sequence of bytes and has no tolerance for such a change. The visual similarity and the hash difference are not in conflict: they describe two different things, what the image looks like and what its underlying bytes are.

## 8. Part F: controlled password dictionary test

```
cat > lab4_wordlist.txt
0000
1234
password
admin
qwerty
```

StegSeek was not installed yet. The shell's command-not-found helper suggested `sudo apt install stegseek`; I accepted and it installed from the Kali repository.

![Wordlist creation and the stegseek installation prompt](screenshots/F_01_wordlist_and_stegseek_install.png)

Once installed, StegSeek (version 0.6) ran against the stego image and the small wordlist:

```
StegSeek 0.6 - https://github.com/RickdeJager/StegSeek

[i] Found passphrase: "1234"
[i] Original filename: "secret.txt".
[i] Extracting to "tower_stego_lab4.bmp.out".
```

StegSeek recovered the password 1234 from the wordlist and correctly reported the name of the file that had been hidden, secret.txt, confirming that the dictionary attack succeeds when the real password is included in the list.

![StegSeek result: passphrase found](screenshots/F_02_stegseek_result_1234.png)

## 9. Part G: independent student task

### 9.1 Hidden note

I wrote `Brisco_Fokemg_hidden_note.txt` with my name, registration number, the date, a note on where the file was created, and my own explanation of steganography and why it matters in forensics (reproduced in full in `outputs/hidden_note_content.txt`): steganography hides the existence of information inside an ordinary file rather than just making it unreadable, LSB substitution changes pixel bytes by an amount too small to see, and an examiner who checks only visible content can miss what is hidden, which is why hash comparison and dedicated tools matter.

![Content of the hidden note](screenshots/G_01_hidden_note_content.png)

### 9.2 Embedding with my own password

```
sha256sum Brisco_Fokemg_hidden_note.txt
steghide embed -ef Brisco_Fokemg_hidden_note.txt -cf tower_original_image_for_lab.bmp -sf my_stego_image.bmp -p admin
sha256sum my_stego_image.bmp
```

```
a0e686e584558917c9c5a4499f89dd1012ee4a433bbad06ef562cabf3afb3206  Brisco_Fokemg_hidden_note.txt
a7bad9819ee40817189a2c8ca64d66a7898c328359cf8eaed0c91c43a6b6d544  my_stego_image.bmp
```

I chose the password "admin" for this independent exercise, and deliberately kept it inside my own wordlist afterwards so the recovery test in section 9.4 could succeed, rather than making the test impossible.

![Hashing the note and embedding it with password admin](screenshots/G_02_hash_note_and_embed_admin.png)

### 9.3 Extraction and verification

```
steghide extract -sf my_stego_image.bmp -xf extracted/my_extracted_note.txt -p admin
diff Brisco_Fokemg_hidden_note.txt extracted/my_extracted_note.txt
sha256sum Brisco_Fokemg_hidden_note.txt extracted/my_extracted_note.txt
```

`diff` produced no output and both files share the same SHA-256 (`a0e686e5...`), so the note was recovered unchanged.

![Extraction and hash comparison for the student note](screenshots/G_03_hash_mystego_extract_verify.png)

### 9.4 Password recovery test

```
cat > my_wordlist.txt
0000
1234
password
admin
qwerty

stegseek my_stego_image.bmp my_wordlist.txt
```

```
StegSeek 0.6 - https://github.com/RickdeJager/StegSeek

[i] Found passphrase: "admin"
[i] Original filename: "Brisco_Fokemg_hidden_note.txt".
[i] Extracting to "my_stego_image.bmp.out".
```

StegSeek found the password "admin" and correctly named the hidden file, repeating the result of Part F on my own evidence.

![My wordlist and the StegSeek result for password admin](screenshots/G_04_my_wordlist_and_stegseek_admin.png)

## 10. Errors and limitations

- The proof of reviewing the Module 8 material before starting is still missing from my evidence; it needs to be added as a screenshot before submission.
- The Downloads folder's icon label for the carrier image appears to show a leading underscore, while every command used the name without one and none of them failed; I treat this as a display artefact rather than a real file name difference, as explained in section 2.3.
- StegSeek was not pre-installed on the VM and had to be installed mid-lab with `apt`, triggered by the shell's command-not-found suggestion; this is documented rather than hidden.
- Both wordlists (`lab4_wordlist.txt` and `my_wordlist.txt`) were built to contain the real password, so both dictionary tests succeeded; I did not test what StegSeek reports when the real password is absent from the list.
- The `xxd` comparison was limited to the first 64 bytes of each file; the exact byte positions where the two images start to differ were not located or counted.
- The three leftover files from the previous lab in `~/Downloads` were not touched and played no part in this lab.

## 11. Conclusion

Steghide embedded a short evidence file inside a BMP carrier using a password, and extracting it with the same password returned a file identical to the original, confirmed by `diff` and by matching SHA-256 hashes. The carrier and the stego image kept the same file size and the same first bytes, yet their full-file hashes differ completely, and no trace of the hidden file's name or content showed up in a plain `strings` search, which illustrates why steganography is judged by hashing and targeted tools and not by looking at a file. StegSeek then recovered the password 1234 from a small wordlist that contained it, and the same tool, wordlist approach and verification steps were repeated on my own hidden note and my own password, with the same successful result.
