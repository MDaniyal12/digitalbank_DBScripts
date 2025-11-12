CREATE OR REPLACE PROCEDURE digitalbanking.get_customer_addresses_json(
    IN  p_customer_id BIGINT,
    OUT p_json TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
  SELECT COALESCE(
           jsonb_agg(
             jsonb_build_object(
'address_id',  ca.id,
               'address_type',  ca.address_type::text,
               'line1',         ca.line1,
               'line2',         ca.line2,
               'postal_code',   ca.postal_code,
               'city_name',     ci.city_name,
               'region_name',   rg.region_name,
               'country_name',  co.country_name,
               'primary',       ca.is_primary
             )
             ORDER BY ca.is_primary DESC, ca.id
           ), '[]'::jsonb
         )::text
    INTO p_json
  FROM digitalbanking.customer_address ca
  LEFT JOIN digitalbanking.city    ci ON ci.id = ca.city_id
  LEFT JOIN digitalbanking.region  rg ON rg.id = ca.region_id
  LEFT JOIN digitalbanking.country co ON co.id = ca.country_id
  WHERE ca.customer_id = p_customer_id
    AND ca.is_deleted = FALSE;
END;
$$;

CREATE OR REPLACE FUNCTION digitalbanking.get_customer_addresses_json_fn(p_customer_id BIGINT)
RETURNS TEXT
AS $$
DECLARE v_json TEXT;
BEGIN
  CALL digitalbanking.get_customer_addresses_json(p_customer_id, v_json);
  RETURN v_json;
END;
$$ LANGUAGE plpgsql;
