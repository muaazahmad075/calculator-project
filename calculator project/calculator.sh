#!/bin/bash
# Simple Calculator using Shell Scripting

HISTORY_FILE="history.txt"

# Ask until the user enters a valid number
read_number() {
    local input
    while true; do
        read -r -p "$2" input || exit 0
        if [[ $input =~ ^-?[0-9]+(\.[0-9]+)?$ ]]; then
            printf -v "$1" '%s' "$input"
            return
        fi
        echo "Invalid number, try again."
    done
}

# Calculate with bc and add a leading zero (.5 -> 0.5)
calculate() {
    echo "scale=4; $1" | bc -l | sed 's/^\./0./; s/^-\./-0./'
}

show_result() {
    echo "Result: $1 = $2"
    echo "$1 = $2" >> "$HISTORY_FILE"
}

while true; do
    echo
    echo "====== CALCULATOR ======"
    echo "1) Addition"
    echo "2) Subtraction"
    echo "3) Multiplication"
    echo "4) Division"
    echo "5) Modulus"
    echo "6) Power"
    echo "7) Square Root"
    echo "8) View History"
    echo "9) Clear History"
    echo "0) Exit"
    read -r -p "Enter your choice: " choice || exit 0

    case $choice in
        1|2|3|4|5|6)
            read_number a "Enter first number: "
            read_number b "Enter second number: "
            ;;
    esac

    case $choice in
        1) show_result "$a + $b" "$(calculate "$a + $b")" ;;
        2) show_result "$a - $b" "$(calculate "$a - $b")" ;;
        3) show_result "$a * $b" "$(calculate "$a * $b")" ;;
        4)
            if [[ $(echo "$b == 0" | bc) -eq 1 ]]; then
                echo "Error: cannot divide by zero."
            else
                show_result "$a / $b" "$(calculate "$a / $b")"
            fi
            ;;
        5)
            if [[ $a == *.* || $b == *.* ]]; then
                echo "Error: modulus needs whole numbers."
            elif [[ $(echo "$b == 0" | bc) -eq 1 ]]; then
                echo "Error: cannot divide by zero."
            else
                show_result "$a % $b" "$(echo "$a % $b" | bc)"
            fi
            ;;
        6)
            if [[ $b == *.* ]]; then
                echo "Error: the power must be a whole number."
            elif [[ $(echo "$a == 0 && $b < 0" | bc) -eq 1 ]]; then
                echo "Error: zero cannot have a negative power."
            else
                show_result "$a ^ $b" "$(calculate "$a ^ $b")"
            fi
            ;;
        7)
            read_number a "Enter a number: "
            if [[ $a == -* ]]; then
                echo "Error: no square root of a negative number."
            else
                show_result "sqrt($a)" "$(calculate "sqrt($a)")"
            fi
            ;;
        8)
            if [[ -s $HISTORY_FILE ]]; then
                cat "$HISTORY_FILE"
            else
                echo "No history yet."
            fi
            ;;
        9) > "$HISTORY_FILE"; echo "History cleared." ;;
        0) echo "Goodbye!"; exit 0 ;;
        *) echo "Invalid choice." ;;
    esac
done