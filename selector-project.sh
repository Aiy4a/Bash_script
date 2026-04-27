#!/bin/bash

# making sure only admin can use the script
if [ "$EUID" -ne 0 ]
then
  echo "Error: Please run this script with sudo."
  exit 
fi

options=(
    "Add User          Add a user to the system."
    "Modify User       Modify an existing user."
    "Delete User       Delete an existing user."
    "List Users        List all users on the system."
    "Add Group         Add a user group to the system."
    "Modify Group      Modify a group and its list of members."
    "Delete Group      Delete an existing group."
    "List Groups       List all groups on the system."
    "Disable User      Lock the user account."
    "Enable User       Unlock the user account."
    "Change Password   Change Password of a user."
    "About             Information about this program."
    "Exit"
)

echo -e "---------------------- Main Menu ----------------------\n"
PS3="Enter the number of your choice (1-13): "

select choice in "${options[@]}"
do 
    case $REPLY in
	    1)#Add User 
            read -p "Enter new username: " username

            if [[ -z "$username" ]]
	    then
                echo "Error: Username cannot be empty."
            elif id "$username" &>/dev/null   #if id username returns 1 , means that user doesn't exsist
	    then
                echo "Error: User '$username' already exists."
            else
                read -p "Enter Full Name (Comment): " fullname
                read -p "Enter Shell (default: /bin/bash): " usershell
               	if  [[ -z "$usershell" ]]; then  usershell="/bin/bash";fi

		#start the command
                CMD="useradd -m -s $usershell"

		#add a comment if entered
                if [[ -n "$fullname" ]] ; then  CMD="$CMD -c \"$fullname\"" ; fi

                # Add the username at end
                CMD="$CMD $username"

                # 4. Execute the built command
                if eval $CMD
	       	then
                    echo "SUCCESS: User $username created."

                    read -p "Set a password for $username now? (y/n): " setpass
                    if [[ "$setpass" == "y" ]]; then
                        passwd "$username"
                    fi
                else
                    echo "FAILED: Check your syntax."
                fi
            fi
	    ;;

        2)#Modify User 
            read -p "Enter username to modify: " username
            read -p "Enter new login name: " newname
            if [[ -n "$username" && -n "$newname" ]]
	    then
                if id "$username" &>/dev/null    #0 =true 
	       	then
                    usermod -l "$newname" "$username" 
		    echo "SUCCESS: Name changed to $newname."
                else
                    echo "Error: Current user $username does not exist."
                fi
            else
                echo "Invalid: Both current and new usernames are required."  
            fi
            ;;

        3)#Delete User
            read -p "Enter username to delete: " username
            if id "$username" &>/dev/null
	    then
                read -p "Delete home directory too? (y/n): " confirm
                if [ "$confirm" == "y" ]; then
                    userdel -r "$username" 2>/dev/null
                    echo "SUCCESS: User and home folder removed."
                else
                    userdel "$username" 
                    echo "SUCCESS: User removed (home folder kept)."
                fi
            else
                echo "Error: User $username does not exist."
            fi
            ;;

        4)#List Users
            awk -F':' '{ if ($3 >= 1000 && $3 != 65534) print "Username: " $1 "\t\tUID: " $3 }' /etc/passwd
            ;;

        5)#Add Group
            read -p "Enter new group name: " gname
            if [[ -n "$gname" ]]; then
                if getent group "$gname" &>/dev/null
	       	then
                    echo "Error: Group $gname already exists."
                else
                    groupadd "$gname" 
		    echo "SUCCESS: Group $gname created."
                fi
            else
                echo "Invalid: Enter a groupname."
            fi
            ;;

        6)#Modify Group
            read -p "Enter group name: " gname
            read -p "Enter username to add to $gname: " uname
            if [[ -n "$gname" && -n "$uname" ]]
	    then
                if getent group "$gname" &>/dev/null && id "$uname" &>/dev/null
	       	then
                    usermod -aG "$gname" "$uname"
                    echo "SUCCESS: $uname added to $gname."
                else
                    echo "Error: Either group '$gname' or user '$uname' does not exist."
                fi
            else
                echo "Invalid: Group and username are both required."
            fi
            ;;

        7)#Delete Group
            read -p "Enter group name to delete: " gname
            if getent group "$gname" &>/dev/null
	    then
                groupdel "$gname" 
		echo "SUCCESS: Group $gname removed."
            else
                echo "Error: Group $gname does not exist."
            fi
            ;;

        8)#List Groups
            getent group | awk -F':' '{ if ($3 >= 1000) print "Group: " $1 "\t\tGID: " $3 }'
            ;;

        9)#Disable User
            read -p "Enter username to disable: " username
            if id "$username" &>/dev/null
	    then
                usermod -L "$username" 
	       	echo "SUCCESS: User $username account locked."
            else
                echo "Error: User $username does not exist."
            fi
            ;;

        10)#Enable User
            read -p "Enter username to enable: " username
            if id "$username" &>/dev/null
	    then
                usermod -U "$username" 
	       	echo "SUCCESS: User $username account unlocked."
            else
                echo "Error: User $username does not exist."
            fi
            ;;

        11)#Change Password
            read -p "Enter username to change password: " username
            if id "$username" &>/dev/null
	    then
                passwd "$username"
            else
                echo "Error: User $username does not exist."
            fi
            ;;

        12)#About 
            echo "System Administration Script v1.0"
            echo "Can be used to manage users and groups on the system"
            ;;

        13)#Exit
            echo "Exiting..."
            break
            ;;

        *) 
            echo "Invalid option. Please choose 1-13."
            ;;
    esac
done
