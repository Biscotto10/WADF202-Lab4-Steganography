# Commands used, in order

Kali Linux VM, user brisco, working directory `~/WADF202-Lab4`.

## Setup

```
steghide --version
mkdir -p ~/WADF202-Lab4/{evidence,partA,partB,partC,partD,partE,partF,partG}
cd ~/WADF202-Lab4
```

The carrier image was downloaded through the browser into `~/Downloads` beforehand.

## Part A, prepare and preserve the evidence

```
cd ~/WADF202-Lab4/evidence
cp ~/Downloads/tower_original_image_for_lab.bmp .
tree
cd ~/WADF202-Lab4/partA
cp ../evidence/tower_original_image_for_lab.bmp .
ls -l
file tower_original_image_for_lab.bmp
sha256sum tower_original_image_for_lab.bmp | tee hash_original.txt
chmod a-w ../evidence/tower_original_image_for_lab.bmp
ls -l ../evidence
```

## Part B, create the secret evidence file

```
cd ~/WADF202-Lab4/partB
nano secret.txt
cat secret.txt
sha256sum secret.txt | tee hash_secret.txt
```

## Part C, embed with Steghide

```
cd ~/WADF202-Lab4/partC
cp ../partA/tower_original_image_for_lab.bmp .
cp ../partB/secret.txt .
steghide embed -ef secret.txt -cf tower_original_image_for_lab.bmp -sf tower_stego_lab4.bmp -p 1234
ls -l tower_original_image_for_lab.bmp tower_stego_lab4.bmp
sha256sum tower_stego_lab4.bmp | tee hash_stego.txt
```

## Part D, extract and verify

```
cd ~/WADF202-Lab4/partD
cp ../partC/tower_stego_lab4.bmp .
mkdir -p extracted
steghide extract -sf tower_stego_lab4.bmp -xf extracted/extracted_secret.txt -p 1234
diff ../partB/secret.txt extracted/extracted_secret.txt && echo "identiques"
sha256sum ../partB/secret.txt extracted/extracted_secret.txt
```

## Part E, compare carrier and stego images

```
cd ~/WADF202-Lab4/partE
cp ../partA/tower_original_image_for_lab.bmp .
cp ../partC/tower_stego_lab4.bmp .
ls -l tower_original_image_for_lab.bmp tower_stego_lab4.bmp
sha256sum tower_original_image_for_lab.bmp tower_stego_lab4.bmp
xxd -l 64 tower_original_image_for_lab.bmp
xxd -l 64 tower_stego_lab4.bmp
strings tower_stego_lab4.bmp | grep -iE "secret|password|steghide"
```

## Part F, controlled password dictionary test

```
cd ~/WADF202-Lab4/partF
cp ../partC/tower_stego_lab4.bmp .
cat > lab4_wordlist.txt <<'EOF'
0000
1234
password
admin
qwerty
EOF
stegseek tower_stego_lab4.bmp lab4_wordlist.txt | tee stegseek_result.txt
```

`stegseek` was not installed yet; the shell's command-not-found helper offered `sudo apt install stegseek`, which was accepted, then the command above was re-run.

## Part G, independent student task

```
cd ~/WADF202-Lab4/partG
nano Brisco_Fokemg_hidden_note.txt
cat Brisco_Fokemg_hidden_note.txt
cp ../partA/tower_original_image_for_lab.bmp .
sha256sum Brisco_Fokemg_hidden_note.txt | tee hash_note.txt
steghide embed -ef Brisco_Fokemg_hidden_note.txt -cf tower_original_image_for_lab.bmp -sf my_stego_image.bmp -p admin
sha256sum my_stego_image.bmp | tee hash_my_stego.txt
mkdir -p extracted
steghide extract -sf my_stego_image.bmp -xf extracted/my_extracted_note.txt -p admin
diff Brisco_Fokemg_hidden_note.txt extracted/my_extracted_note.txt && echo "identiques"
sha256sum Brisco_Fokemg_hidden_note.txt extracted/my_extracted_note.txt
cat > my_wordlist.txt <<'EOF'
0000
1234
password
admin
qwerty
EOF
stegseek my_stego_image.bmp my_wordlist.txt | tee my_stegseek_result.txt
```
