#!/bin/bash

REPORT_DIR="reports"

mkdir -p "$REPORT_DIR"

generate_report_for_file() {
    local file="$1"

    if [ ! -f "$file" ]; then
        echo "Ошибка: файл '$file' не найден."
        return 1
    fi

    local lines words chars size modified
    lines=$(wc -l < "$file")
    words=$(wc -w < "$file")
    chars=$(wc -m < "$file")
    size=$(du -h "$file" | cut -f1)
    modified=$(date -r "$file" "+%Y-%m-%d %H:%M:%S")

    echo "Файл: $file" >> "$CURRENT_REPORT"
    echo "Строк: $lines" >> "$CURRENT_REPORT"
    echo "Слов: $words" >> "$CURRENT_REPORT"
    echo "Символов: $chars" >> "$CURRENT_REPORT"
    echo "Размер: $size" >> "$CURRENT_REPORT"
    echo "Последнее изменение: $modified" >> "$CURRENT_REPORT"
    echo "--------------------------" >> "$CURRENT_REPORT"

    echo "Добавлен в отчет: $file"
}

generate_report_for_directory() {
    local dir="$1"

    if [ ! -d "$dir" ]; then
        echo "Ошибка: директория '$dir' не найдена."
        return 1
    fi

    local count=0

    while IFS= read -r file
    do
        generate_report_for_file "$file"
        ((count++))
    done < <(find "$dir" -type f -name "*.txt")

    echo "Всего обработано файлов: $count" >> "$CURRENT_REPORT"
    echo "Обработано txt-файлов: $count"
}

while true
do
    echo
    echo "===== Генератор отчетов ====="
    echo "1. Создать отчет по одному файлу"
    echo "2. Создать отчет по всем .txt файлам в директории"
    echo "3. Показать список отчетов"
    echo "4. Открыть последний отчет"
    echo "5. Выход"
    echo "============================="
    read -p "Выберите пункт меню: " choice

    case "$choice" in
        1)
            read -p "Введите путь к файлу: " file_path

            CURRENT_REPORT="$REPORT_DIR/report_$(date +%Y%m%d_%H%M%S).txt"
            echo "Отчет создан: $(date '+%Y-%m-%d %H:%M:%S')" > "$CURRENT_REPORT"
            echo "==========================" >> "$CURRENT_REPORT"

            generate_report_for_file "$file_path"
            ;;

        2)
            read -p "Введите путь к директории: " dir_path

            CURRENT_REPORT="$REPORT_DIR/report_$(date +%Y%m%d_%H%M%S).txt"
            echo "Отчет создан: $(date '+%Y-%m-%d %H:%M:%S')" > "$CURRENT_REPORT"
            echo "==========================" >> "$CURRENT_REPORT"

            generate_report_for_directory "$dir_path"
            ;;

        3)
            echo "Список отчетов:"
            ls -lh "$REPORT_DIR"
            ;;

        4)
            last_report=$(ls -t "$REPORT_DIR"/*.txt 2>/dev/null | head -n 1)

            if [ -z "$last_report" ]; then
                echo "Отчеты пока не созданы."
            else
                echo "Последний отчет: $last_report"
                cat "$last_report"
            fi
            ;;

        5)
            echo "Выход."
            exit 0
            ;;

        *)
            echo "Ошибка: неверный пункт меню."
            ;;
    esac
done
