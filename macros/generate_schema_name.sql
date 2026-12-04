{% macro generate_schema_name(custom_schema_name, node) -%}
  {%- set is_prod = target.name == 'prod' or env_var('DBT_CLOUD_ENVIRONMENT_TYPE', '') == 'prod' -%}
  {%- if is_prod and custom_schema_name -%}
    {{ custom_schema_name | trim }}
  {%- else -%}
    {{ target.schema }}{% if custom_schema_name %}_{{ custom_schema_name | trim }}{% endif %}
  {%- endif -%}
{%- endmacro %}