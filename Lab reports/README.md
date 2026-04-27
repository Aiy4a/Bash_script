# Linux Bash Scripting Labs

This repository contains a collection of Bash scripts developed across three lab sessions, focusing on automation, conditional logic, file management, and advanced text processing using `sed` and `awk`.

## 📂 Laboratory Overview

### Lab 1: Scripting Fundamentals & File Operations
This lab focuses on basic script structure, variable handling, and file manipulation.
* **Greeting Script:** Interactively captures user input to provide a personalized system welcome.
```bash
#!/bin/bash
echo -n "Please enter your name: "
read username
echo "Hello, $username! Welcome to the system."
```
* **Variable Scope:** Demonstrates the difference between local and exported variables using `export` and `source` to share data between child and parent scripts.
* **Enhanced `mycp`:** A robust copy utility that handles both single-file copying and moving multiple source files into a target directory with error checking.
```bash
#!/bin/bash
# copy script
if [ $# -lt 2 ]; then
    echo "Error, please enter 2 or more arguments"
    exit 1
fi

args=($*)

if [ $# -eq 2 ]; then
    cp "${args[0]}" "${args[1]}"
    if [ $? -eq 0 ]; then
        echo "Copied ${args[0]} to ${args[1]}"
    else
        echo "error"
    fi
else
    dir="${args[$#-1]}"
    if [ ! -d "$dir" ]; then
        echo "Error: $dir is not a directory"
        exit 1
    fi
    for ((i=0; i<$#-1; i++))
    do
        cp "${args[$i]}" "$dir"
        echo "Copied ${args[$i]} to $dir"
    done
fi
```
* **Navigation Tools (`mycd` & `myls`):** Custom implementations of directory navigation and listing that provide user-friendly feedback and handle non-existent paths gracefully.
```bash
#!/bin/bash
if [ $# -eq 0 ]; then
    cd ~
    echo "Changed directory to $HOME"
else
    cd "$1" 2> /dev/null
    if [ $? -eq 0 ]; then
        echo "Changed directory to $(pwd)"
    else
        echo "no such directory"
    fi
fi
```


### Lab 2: Conditional Logic & Automation
This lab focuses on decision-making structures and bulk system operations.
* **Character & String Validation:** Uses `case` and regex patterns to identify if user input is Upper Case, Lower Case, a Number, or a Mix.
* **Bulk Permission Manager (`mychmod`):** Uses `for` loops to automatically grant execute permissions to all items within a specified directory.
* **Home Directory Backup:** A script that identifies files (ignoring directories) in the home path and archives them into a dedicated backup folder.
```bash
#!/bin/bash
backup_dir="$HOME/backup"
mkdir -p "$backup_dir"

for item in $HOME/*
do
    if [ -f "$item" ]; then # to ignore directories
        cp "$item" "$backup_dir"
    fi
done
echo "Backup completed. Files copied to $backup_dir"
```

* **Grade Evaluator:** Implements academic grading logic using both `if-elif-else` and `case` statements to categorize scores.

```bash
#!/bin/bash
read -p "Enter your grade: " grade

case "$grade" in
    "") echo "No grade entered." ;;
    [8-9][0-9]|100) echo "Excellent" ;;
    7[0-9]) echo "Good" ;;
    [5-6][0-9]) echo "Pass" ;;
    [1-4][0-9]|0) echo "Fail" ;;
    *) echo "Invalid input" ;;
esac
#!/bin/bash
if [ $# -eq 0 ]; then
    cd ~
    echo "Changed directory to $HOME"
else
    cd "$1" 2> /dev/null
    if [ $? -eq 0 ]; then
        echo "Changed directory to $(pwd)"
    else
        echo "no such directory"
    fi
fi
```

### Lab 3: Text Processing & Administrative Automation
This lab focuses on advanced data manipulation and automated user administration.
* **`sed` Stream Editor:** Demonstrates precise text filtering, such as deleting specific lines, excluding patterns, and global string substitution.
* **`awk` Data Extraction:** * Filters and prints specific fields like full names, UIDs, and home directories from system files.
    * Performs numerical comparisons (UID > 500) and mathematical calculations like summing account IDs.
* **Automated User Provisioning:**
    * **`addusers`:** Creates multiple users based on a suffix and count, generates secure random passwords via `openssl`, and logs credentials to a file.
    * **`addusersfromfile`:** Processes a CSV file to bulk-create system accounts and manage unique usernames.

```bash
#!/bin/bash
# Usage: ./addusers suffix count outfile.txt
if [ $# -eq 3 ]; then
    suffix=$1
    count=$2
    outfile=$3

    for i in $(seq 1 $count)
    do
        username="${suffix}${i}"
        
        # Check if user exists
        id "$username" &>/dev/null
        while [ $? -eq 0 ]
        do
            username="${suffix}${RANDOM}"
            id "$username" &>/dev/null
        done

        useradd "$username"
        pass=$(openssl rand -base64 10)
        echo "$pass" | passwd --stdin "$username" >/dev/null
        chage -d 0 "$username"
        echo "$username, $pass" >> "$outfile"
    done
else
    echo "please insert suffix, count, and outfile.txt"
fi
```
* **Automated Emailing:** A script that reads account logs and uses `curl` to automatically send credential notifications via an SMTP server.
```bash
#!/bin/bash
input_file=$1
sender="oreog00636@gmail.com"
token_password="zetmdkrpqvtvtmyj"

while read line
do
    username=$(echo $line | cut -d "," -f1)
    password=$(echo $line | cut -d "," -f2)
    receiver=$(echo $line | cut -d "," -f3)
    sub="ITI bash email"
    fname=$(echo $username | tr -d [0-9])
    
    mes="Dear $fname,\nYour username is $username and your password is $password.\nThis email was sent to you by $sender."

    curl --url "smtps://smtp.gmail.com:465" --ssl-reqd \
      --mail-from "$sender" \
      --mail-rcpt "$receiver" \
      --user "$sender:$token_password" \
      -T <(echo -e "From: $sender\nTo: $receiver\nSubject: $sub\n\n$mes")
done < "$input_file"
```
---

## 🛠️ Technologies & Tools Used
* **Shell:** Bash
* **Text Processing:** `sed`, `awk`, `grep`, `cut`, `tr`
* **System Tools:** `useradd`, `chage`, `openssl`, `chmod`
* **Network:** `curl` (SMTP communication)

## 🚀 How to Run
Ensure the scripts have execute permissions:
```bash
chmod +x script_name.sh
./script_name.sh
```
*Note: Scripts involving user creation or system file modification may require `sudo` privileges.*