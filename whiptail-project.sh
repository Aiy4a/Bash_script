#!/bin/bash

# making sure only admin can use the script
if [ "$EUID" -ne 0 ]
then
  whiptail --title "Error" --msgbox "Please run this script with sudo." 8 45
  exit 
fi

while true
do
    choice=$(whiptail --title "Main menu" --menu "Choose an option:" 22 70 13 \
        "Add User" "Create a new user" \
        "Modify User" "Rename an existing user" \
        "Delete User" "Remove a user" \
        "List Users" "View all regular users" \
        "Add Group" "Create a new group" \
        "Modify Group" "Add user to a group" \
        "Delete Group" "Remove a group" \
        "List Groups" "View all user groups" \
        "Disable User" "Lock account" \
        "Enable User" "Unlock account" \
        "Change Password" "Update user password" \
        "About" "About this script" \
        "Exit" "Close the script" 3>&1 1>&2 2>&3)

    # Exit if user presses Cancel or chooses Exit
    if [ $? -ne 0 ] || [ "$choice" == "Exit" ]; then
        break
    fi

    case $choice in
        "Add User")
            username=$(whiptail --inputbox "Enter new username:" 8 45 3>&1 1>&2 2>&3)
            if [[ -z "$username" ]]
	    then
                whiptail --msgbox "Error: Username cannot be empty." 8 45
            elif id "$username" &>/dev/null
	    then
                whiptail --msgbox "Error: User '$username' already exists." 8 45
            else
                fullname=$(whiptail --inputbox "Enter Full Name (Comment):" 8 45 3>&1 1>&2 2>&3)
                usershell=$(whiptail --inputbox "Enter Shell (default: /bin/bash):" 8 45 "/bin/bash" 3>&1 1>&2 2>&3)
                
                CMD="useradd -m -s $usershell"
                if [[ -n "$fullname" ]]; then CMD="$CMD -c \"$fullname\""; fi
                CMD="$CMD $username"

                if eval $CMD
	       	then
                    if whiptail --yesno "SUCCESS: User $username created. Set password now?" 8 45; then
                        clear
                        passwd "$username"
                    fi
                else
                    whiptail --msgbox "FAILED: Check your syntax." 8 45
                fi
            fi
            ;;

        "Modify User")
            username=$(whiptail --inputbox "Enter username to modify:" 8 45 3>&1 1>&2 2>&3)
            newname=$(whiptail --inputbox "Enter new login name:" 8 45 3>&1 1>&2 2>&3)
            if [[ -n "$username" && -n "$newname" ]]
	    then
                if id "$username" &>/dev/null
	       	then
                    usermod -l "$newname" "$username"
                    whiptail --msgbox "SUCCESS: Name changed to $newname." 8 45
                else
                    whiptail --msgbox "Error: Current user $username does not exist." 8 45
                fi
            else
                whiptail --msgbox "Invalid: Both current and new names are required." 8 45
            fi
            ;;

        "Delete User")
            username=$(whiptail --inputbox "Enter username to delete:" 8 45 3>&1 1>&2 2>&3)
            if id "$username" &>/dev/null
	    then
                if whiptail --yesno "Delete home directory too for $username?" 8 45
	       	then
                    userdel -r "$username" 2>/dev/null
                    whiptail --msgbox "SUCCESS: User and home folder removed." 8 45
                else
                    userdel "$username"
                    whiptail --msgbox "SUCCESS: User removed (home folder kept)." 8 45
                fi
            else
                whiptail --msgbox "Error: User $username does not exist." 8 45
            fi
            ;;

        "List Users")
            userlist=$(awk -F':' '{ if ($3 >= 1000 && $3 != 65534) print $1 " (UID: " $3 ")" }' /etc/passwd)
            whiptail --title "Regular Users" --msgbox "$userlist" 20 50
            ;;

        "Add Group")
            gname=$(whiptail --inputbox "Enter new group name:" 8 45 3>&1 1>&2 2>&3)
            if [[ -n "$gname" ]]
	    then
                if getent group "$gname" &>/dev/null
		then
                    whiptail --msgbox "Error: Group $gname already exists." 8 45
                else
                    groupadd "$gname"
                    whiptail --msgbox "SUCCESS: Group $gname created." 8 45
                fi
            fi
            ;;

        "Modify Group")
            gname=$(whiptail --inputbox "Enter group name:" 8 45 3>&1 1>&2 2>&3)
            uname=$(whiptail --inputbox "Enter username to add to $gname:" 8 45 3>&1 1>&2 2>&3)
            if getent group "$gname" &>/dev/null && id "$uname" &>/dev/null
	    then
                usermod -aG "$gname" "$uname"
                whiptail --msgbox "SUCCESS: $uname added to $gname." 8 45
            else
                whiptail --msgbox "Error: Either group or user does not exist." 8 45
            fi
            ;;

        "Delete Group")
            gname=$(whiptail --inputbox "Enter group name to delete:" 8 45 3>&1 1>&2 2>&3)
            if getent group "$gname" &>/dev/null
	    then
                groupdel "$gname"
                whiptail --msgbox "SUCCESS: Group $gname removed." 8 45
            else
                whiptail --msgbox "Error: Group $gname does not exist." 8 45
            fi
            ;;

        "List Groups")
            grouplist=$(getent group | awk -F':' '{ if ($3 >= 1000) print $1 " (GID: " $3 ")" }')
            whiptail --title "User Groups" --msgbox "$grouplist" 20 50
            ;;

        "Disable User" | "Enable User")
            username=$(whiptail --inputbox "Enter username:" 8 45 3>&1 1>&2 2>&3)
            if id "$username" &>/dev/null
	    then
                if [ "$choice" == "Disable User" ]
	       	then
                    usermod -L "$username"
                    whiptail --msgbox "SUCCESS: Account locked." 8 45
                else
                    usermod -U "$username"
                    whiptail --msgbox "SUCCESS: Account unlocked." 8 45
                fi
            else
                whiptail --msgbox "Error: User does not exist." 8 45
            fi
            ;;

        "Change Password")
            username=$(whiptail --inputbox "Enter username:" 8 45 3>&1 1>&2 2>&3)
            if id "$username" &>/dev/null
	    then
                clear
                passwd "$username"
                read -n1 -r -p "Password updated. Press any key to return to menu..."
            else
                whiptail --msgbox "Error: User does not exist." 8 45
            fi
            ;;

        "About")
            whiptail --title "About" --msgbox "System Administration Script v1.0\n\nManage users and groups through a simple TUI." 10 50
            ;;
    esac
done

clear
echo "Exiting...."
