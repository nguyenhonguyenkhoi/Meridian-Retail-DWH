{% macro generate_schema_name(custom_schema_name, node) -%}
    {# TODO: Định nghĩa routing schema cho staging, intermediate và mart.
       Có thể giữ riêng schema Silver và Gold. #}
    {{ target.schema if custom_schema_name is none else custom_schema_name | trim }}
{%- endmacro %}
