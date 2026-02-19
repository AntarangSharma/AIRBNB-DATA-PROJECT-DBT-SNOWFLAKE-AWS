{% snapshot dim_listings %}

{{
    config(
      target_schema='gold',
      target_database='AIRBNB',
      unique_key='LISTING_ID',
      strategy='timestamp',
      updated_at='LISTINGS_CREATED_AT',
      dbt_valid_to_current="to_date('9999-12-31')"
    )
}}

select * from {{ ref('listings') }}

{% endsnapshot %}
