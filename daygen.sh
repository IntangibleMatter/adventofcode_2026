#!/usr/bin/bash

CURRDATE=$(date +%d)

DATEFMT=$(printf "%02d" $CURRDATE)

mkdir $DATEFMT
cp ./template.gd "$DATEFMT/part1.gd"
touch "$DATEFMT/input.txt"
touch "$DATEFMT/demoin.txt"
