#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

ui::table::header() {
    local output=""
    local column_index=0

    local column_width
    local column_specification
    local column_label
    local column_text_alignment
    local column_content
    local column_fill_width
    local column_fill
    local column_output

    local fixed_columns_width=0
    local flexible_column_index=0
    local flexible_column_count=0
    local flexible_column_width=0
    local corner_count=2
    local available_width=0

    local -a header_arguments=("$@")
    local argument_count=${#header_arguments[@]}
    local column_count=$((argument_count / 2))

    # Validate argument count
    if ((argument_count % 2 != 0)); then
        printf 'Error: Expected column specification and label pairs.\n' >&2
        return 1
    fi

    # Calculate fixed and flexible column widths
    while ((column_index < argument_count)); do
        column_specification="${header_arguments[column_index]}"
        column_width="${column_specification%%:*}"

        if [[ "$column_width" == "*" ]]; then
            ((flexible_column_count += 1))
        else
            ((fixed_columns_width += column_width))
        fi

        ((column_index += 2))
    done

    # Calculate available width
    available_width=$((TABLE_WIDTH - fixed_columns_width - corner_count - column_count))

    if ((flexible_column_count > 0)); then
        flexible_column_width=$((available_width / flexible_column_count))
    fi

    # Render columns
    column_index=0

    while ((column_index < argument_count)); do
        column_specification="${header_arguments[column_index]}"
        column_label="${header_arguments[column_index + 1]}"

        column_width="${column_specification%%:*}"
        column_text_alignment="${column_specification#*:}"

        # Calculate flexible column width
        if [[ "$column_width" == "*" ]]; then
            if ((flexible_column_index == 0)); then
                column_width=$((available_width - flexible_column_width * (flexible_column_count - 1)))
            else
                column_width=$flexible_column_width
            fi

            ((flexible_column_index += 1))
        fi

        # Calculate column content and fill
        column_content=" $column_label "
        column_fill_width=$((column_width - ${#column_content}))

        ((column_fill_width < 0)) && column_fill_width=0

        printf -v column_fill '%*s' "$column_fill_width" ''
        column_fill="${column_fill// /$UI_SYMBOL_BOX_HORIZONTAL}"

        case "$column_text_alignment" in
            left)
                column_output="${column_content}${column_fill}"
            ;;
            right)
                column_output="${column_fill}${column_content}"
            ;;
        esac

        output+="$column_output$UI_SYMBOL_BOX_HORIZONTAL"

        ((column_index += 2))
    done

    printf '%s%s%s\n' \
        "$UI_SYMBOL_BOX_DOWN_RIGHT" \
        "$output" \
        "$UI_SYMBOL_BOX_DOWN_LEFT"
}

ui::table::row() {
    local output=""
    local column_index=0
    local column_specification
    local column_value
    local column_width
    local column_text_alignment
    local column_output

    local fixed_columns_width=0
    local flexible_column_index=0
    local flexible_column_count=0
    local flexible_column_width=0
    local corner_count=2
    local available_width=0

    local -a row_arguments=("$@")
    local argument_count=${#row_arguments[@]}
    local column_count=$((argument_count / 2))

    # Validate argument count
    if ((argument_count % 2 != 0)); then
        printf 'Error: Expected column specification and value pairs.\n' >&2
        return 1
    fi

    # Calculate fixed and flexible column widths
    while ((column_index < argument_count)); do
        column_specification="${row_arguments[column_index]}"
        column_width="${column_specification%%:*}"

        if [[ "$column_width" == "*" ]]; then
            ((flexible_column_count += 1))
        else
            ((fixed_columns_width += column_width))
        fi

        ((column_index += 2))
    done

    # Calculate available width
    available_width=$((TABLE_WIDTH - fixed_columns_width - corner_count - column_count))

    if ((flexible_column_count > 0)); then
        flexible_column_width=$((available_width / flexible_column_count))
    fi

    # Render columns
    column_index=0

    while ((column_index < argument_count)); do
        column_specification="${row_arguments[column_index]}"
        column_value="${row_arguments[column_index + 1]}"

        column_width="${column_specification%%:*}"
        column_text_alignment="${column_specification#*:}"

        # Calculate flexible column width
        if [[ "$column_width" == "*" ]]; then
            if ((flexible_column_index == 0)); then
                column_width=$((available_width - flexible_column_width * (flexible_column_count - 1)))
            else
                column_width=$flexible_column_width
            fi

            ((flexible_column_index += 1))
        fi

        # Align column content
        case "$column_text_alignment" in
            left)
                printf -v column_output ' %-*s ' "$((column_width - 2))" "$column_value"
            ;;
            right)
                printf -v column_output ' %*s ' "$((column_width - 2))" "$column_value"
            ;;
        esac

        output+="$column_output "

        ((column_index += 2))
    done

    printf '%s%s%s\n' \
        "$UI_SYMBOL_BOX_VERTICAL" \
        "$output" \
        "$UI_SYMBOL_BOX_VERTICAL"
}

ui::table::footer() {
    local column_fill_width=$((TABLE_WIDTH - 2))
    local column_fill

    printf -v column_fill '%*s' "$column_fill_width" ''
    column_fill="${column_fill// /$UI_SYMBOL_BOX_HORIZONTAL}"

    printf '%s%s%s\n' \
        "$UI_SYMBOL_BOX_UP_RIGHT" \
        "$column_fill" \
        "$UI_SYMBOL_BOX_UP_LEFT"
}