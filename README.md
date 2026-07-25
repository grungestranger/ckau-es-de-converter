## About ckau-es-de-converter

Bash script that converts media files from Ckau's game collections to ES-DE format.

The script can be run directly on the android console via Termux.

## Example

We place the file **converter.sh** on the android console in the **/storage/sdcard0** directory.

We have a directory with roms - **/storage/sdcard0/roms**  
(Here we have: nes, snes... and other game-system directories)

There is also an ES-DE home directory: **/storage/sdcard0/ES-DE**  
(Here we have: custom_systems, downloaded_media, gamelists... and other directories)

We place the file **es_systems.xml** on the android console in the **/storage/sdcard0/ES-DE/custom_systems** directory.

And run the script via Termux:  
`bash /storage/sdcard0/converter.sh /storage/sdcard0/roms /storage/sdcard0/ES-DE`

If you need to process only one system, you need to add its name using the following parameter. For example:  
`bash /storage/sdcard0/converter.sh /storage/sdcard0/roms /storage/sdcard0/ES-DE nes`

By default, the script copies **media directory** and **gamelist.xml** from the roms directory to ES-DE directory.
If you need the **media directory** and **gamelist.xml** to be moved from the roms directory, add **--move**. For example:  
`bash /storage/sdcard0/converter.sh /storage/sdcard0/roms /storage/sdcard0/ES-DE --move`

If you need to delete empty child directories in roms directory, add **--delete-empty-sys-dirs**. For example:  
`bash /storage/sdcard0/converter.sh /storage/sdcard0/roms /storage/sdcard0/ES-DE --delete-empty-sys-dirs`

_Created by grungestranger_
