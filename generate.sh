#!/bin/bash

for filename in releases/*.md; do
	sed -e "s/#\([0-9a-f]\{6,7\}\)/\[\1\]\(https:\/\/\github.com\/UPBGE\/blender\/commit\/\1)/g" ${filename} >> Release-notes-version-$(basename ${filename})
done
