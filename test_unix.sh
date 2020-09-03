#!/bin/bash

# _Sidebar.mdというファイルに単純にechoしているため、既に_Sidebar.mdがあった場合内容が削除される　注意
echo -e "**Index**\n\n" >_Sidebar.md
# フォルダが多くなると飛ぶのが面倒なので、[TOC]追加
# TOCに対応していない場合などは考慮していない
#echo -e "[TOC]\n\n---" >>_Sidebar.md

# ファイルへのリンク部分を出力する関数
# $1が検索フォルダ指定
function file_echo () {
  find $1 -maxdepth 1 -type f -name "*.md" | while read FILE ; do
    local FILE2=`echo "${FILE##*/}" | sed -e "s/\.md//"`
    echo "- [$FILE2](${FILE})" >>_Sidebar.md
#    echo "- [$FILE2]" >>_Sidebar.md
  done
}

# フォルダごとに見出しをつけて改行してファイル部分も出力する再帰呼出し用関数
# $1が検索フォルダ指定、$2が階層指定
function folder_echo () {
  # `.`から始まるフォルダだけ避ける
  find $1 -maxdepth 1 -type d | grep -e "[^.].*" | while read DIR ; do
    if test "$DIR" != "$1" ; then
      local MD_FILE_LIST=`find $DIR -type f -name "*.md"`
      if test "$MD_FILE_LIST" == "" ; then
        continue
      fi
      local HEADING="#"
      if test $2 != 0 ; then
        # 階層ごとに見出しレベルを下げたかったので、ここで#を追加する
        # 6階層以下は考慮していない
        for i in `seq 1 $2` ; do
          HEADING+="#"
        done
      else
        echo "" >>_Sidebar.md
      fi
      # フォルダごとに見出しをつける
      echo -e "\n$HEADING ${DIR##*/}" >>_Sidebar.md
      local MD_FILE_LIST2=`find $DIR -mindepth 1 -type f -name "*.md"`
      # 小フォルダ内に*.mdがある場合、再帰呼出し
      if test "$MD_FILE_LIST2" != "" ; then
        folder_echo "$DIR" `expr $2 + 1`
      fi
      local MD_FILE_LIST3=`find $DIR -maxdepth 1 -type f -name "*.md"`
      # フォルダ内に*.mdファイルがある場合、ファイル用関数呼び出し
      if test "$MD_FILE_LIST3" != "" ; then
        echo "" >>_Sidebar.md
        file_echo "$DIR/"
      fi
    fi
  done
}

folder_echo . 0

# このフォルダ直下にあるファイルへのリンク
#echo -e "\n# 直下ファイル" >>_Sidebar.md

file_echo .
