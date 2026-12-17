#!/usr/bin/env bash

# #! /usr/bin/env nix-shell
# #! nix-shell -i bash -p bash ocrmypdf pdftk ghostscript ocamlPackages.cpdf

help() {
  printf "Usage: -[armobch]"
}

all=true
remove=false
merge=false
ocr=false
bookmark=false
compress=false

while getopts 'armobc' flag; do
  case "${flag}" in
    a) all=true ;;
    r) all=false; remove=true ;;
    m) all=false; merge=true ;;
    o) all=false; ocr=true ;;
    b) all=false; bookmark=true ;;
    c) all=false; compress=true ;;
    *) help; exit 1 ;;
  esac
done

remove_pages() {
  input="../$1"
  output="RM_$1"
  delete="$2"

  page_count=$(pdftk "$input" dump_data | awk '/^NumberOfPages:/{print $2}')
  IFS=, read -r -a deleted <<< "$delete"

  declare -A remove
  for page in "${deleted[@]}"; do
    remove["$page"]=1
  done

  keep=()
  for ((page = 1; page <= page_count; page++)); do
    [[ ${remove[$page]+yes} ]] || keep+=("$page")
  done

  if ((${#keep[@]} == 0)); then
    echo "No pages would remain, not creating an output file." >&2
    exit 1
  fi

  pdftk "$input" cat "${keep[@]}" output "$output"
}

remove_all() {
  remove_pages "01_Projekt_und_Qualität.pdf" "2,3,4,5,6,7,8,9,10,11,12,18,19,33,35,39,40,41,52,53,54,55,56"
  remove_pages "02_Klassisches_Projektmanagement.pdf" "4,5,20,24,28,33,43,62,64,65"
  remove_pages "03_Agile_Scrum-2.pdf" "2,3,4,8,9,12,13,16,19,53,60,61"
  remove_pages "04_Agile_Kanban_RUP.pdf" "7,8,17,20,22,24,50,60,61"
  remove_pages "05_IT-Servicemanagement.pdf" "2,3,10,48,49"
  remove_pages "06_Projektcontrolling.pdf" "4,5,6,7,22,61,68,69"
  remove_pages "07_Finanzen.pdf" "3,4,5,6,7,9,19,20,31,33,38,64,65"
  remove_pages "08_Risikomanagement.pdf" "3,4,9,10,11,12,13,14,15,16,17,26,29,54,55"
  remove_pages "09_Kommunikation_und_Führung.pdf" "4,5,18,34,52,53"
  remove_pages "10_Qualitätsmanagement.pdf" "4,5,8,18,57,58,59"
  remove_pages "11_IT-Betrieb.pdf" "2,3,18,54,55"
  remove_pages "12_Testing_and_Config.pdf" "2,5,9,22,24,29,55,56,57"
  remove_pages "13_Lösungsfindung_und_Teamarbeit.pdf" "2,3,5,6,35,54,55"
  remove_pages "14_Repetition.pdf" "2,3,4,5,6,7,8,65,66"
}

bookmark() {
  pdftk ocr.pdf dump_data_utf8 > info.txt

  page=1
  for file in RM_*.pdf; do
    chapter=${file#RM_[0-9][0-9]_}
    chapter=${chapter%.pdf}

    printf 'BookmarkBegin\nBookmarkTitle: %s\nBookmarkLevel: 1\nBookmarkPageNumber: %s\n' \
      "$chapter" "$page" >> info.txt

    count=$(pdftk "$file" dump_data | awk '/^NumberOfPages:/{print $2}')
    page=$((page + count))
  done

  pdftk ocr.pdf update_info_utf8 info.txt output final.pdf
}

compress() {
  gs -sDEVICE=pdfwrite -dNOPAUSE -dBATCH -dPDFSETTINGS=/screen -dCompatibilityLevel=1.4 \
    -dDownsampleColorImages=true -dColorImageDownsampleType=/Bicubic \
    -dColorImageResolution=72 -dColorImageDownsampleThreshold=1.0 \
    -dDownsampleGrayImages=true -dGrayImageDownsampleType=/Bicubic \
    -dGrayImageResolution=72 -dGrayImageDownsampleThreshold=1.0 \
    -dDownsampleMonoImages=true -dMonoImageResolution=72 \
    -dMonoImageDownsampleThreshold=1.0 \
    -dAutoFilterColorImages=false -dColorImageFilter=/DCTEncode \
    -dAutoFilterGrayImages=false -dGrayImageFilter=/DCTEncode \
    -dPassThroughJPEGImages=false -dPassThroughJPXImages=false \
    -sOutputFile=compressed1.pdf final.pdf \
    # -sColorConversionStrategy=Gray \
  cpdf -squeeze compressed1.pdf -o compressed2.pdf
}


{ [ $all = true ] || [ $remove = true ]; } && echo "Removing pages" && remove_all
{ [ $all = true ] || [ $merge = true ]; } && echo "Merging" && pdftk RM_*.pdf cat output merged.pdf
{ [ $all = true ] || [ $ocr = true ]; } && echo "OCR" && ocrmypdf --optimize 3 -l eng+deu --force-ocr --jobs 6 merged.pdf ocr.pdf
{ [ $all = true ] || [ $bookmark = true ]; } && echo "Bookmarks" && bookmark
{ [ $all = true ] || [ $compress = true ]; } && echo "Compress" && compress
