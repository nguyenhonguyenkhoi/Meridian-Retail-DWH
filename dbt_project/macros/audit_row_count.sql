{% macro audit_row_count(relation) %}
    {# TODO: Trả về số dòng để ghi metric audit cho Bronze/Silver/Gold. #}
    select count(*) as row_count from {{ relation }}
{% endmacro %}
