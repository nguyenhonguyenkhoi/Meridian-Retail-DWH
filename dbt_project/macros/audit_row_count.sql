{% macro audit_row_count(relation) %}
    select count(*) as row_count from {{ relation }}
{% endmacro %}
