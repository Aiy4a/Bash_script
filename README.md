# Bash System Administration Menu

This project is a comprehensive **Bash-based Administration Tool** designed to simplify repetitive system management tasks. It provides two distinct interactive approaches—a native Bash loop and a TUI-driven interface—to handle user and group management efficiently while reducing human error.

## 📂 Features

This tool consolidates 13 essential administrative operations into a single interactive menu:

* **User Management:** Add, modify (rename), delete (with optional home directory removal), list regular users, and change passwords.
* **Group Management:** Create new groups, add users to existing groups, delete groups, and list all user groups.
* **Account Security:** Lock (Disable) and Unlock (Enable) specific user accounts.
* **Automated Validation:** Ensures usernames are provided, checks for existing accounts before creation, and enforces root/sudo privileges.

---

## 🛠️ Implementation Approaches

The project showcases two ways to deliver an interactive experience in the terminal:

### 1. Native Bash `select` Loop
* **Portability:** Uses built-in Bash constructs with no external dependencies.
* **Interface:** A lightweight, text-based numbered list displayed directly in the terminal.

### 2. Whiptail Utility (TUI)
* **User Experience:** Provides a professional Graphical User Interface (GUI) style within the terminal using dialog boxes.
* **Interactivity:** Uses intuitive input boxes, message boxes, and yes/no prompts.
* **Requirements:** Requires the `whiptail` package installed on the system.

---

## 🚀 Getting Started

### Prerequisites
* A Linux environment.
* Root or `sudo` privileges are required to modify system files like `/etc/passwd` and `/etc/group`.

### Usage
1.  **Grant Execute Permissions:**
    ```bash
    chmod +x selector-project.sh
    ```
2.  **Run the Script:**
    ```bash
    sudo ./selector-project.sh
    ```

---

## 📝 Script Logic Examples

### User Creation Logic
The script validates that the username is not empty and doesn't already exist before executing the `useradd` command with optional shell and comment details.

```bash
# Example User Creation Check
if [ -z "$username" ]; then
    echo "Error: Username cannot be empty."
elif id "$username" &>/dev/null; then
    echo "Error: User $username already exists."
else
    # Create the user...
    useradd -s "$usershell" -c "$fullname" "$username"
fi
```

### Filtering System Accounts
The tool uses `awk` to filter out system accounts, displaying only regular users with a UID of 1000 or greater.

```bash
awk -F: '($3 >= 1000 && $3 != 65534) { print "Username: " $1 "\tUID: " $3 }' /etc/passwd
```

---

## 🎓 Conclusion
By providing both a lightweight text menu and a rich dialog-driven interface, this project demonstrates the flexibility of shell scripting in delivering practical solutions for different administrative environments and audiences.