CREATE OR REPLACE PROCEDURE digitalbanking.get_customer_details_json(
    IN  p_customer_id BIGINT,
    OUT p_json TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_customer JSONB;
  v_contacts JSONB;
  v_addresses JSONB;
BEGIN
  -- base customer
  SELECT jsonb_build_object(
           'first_name', c.first_name,
           'middle_name', c.middle_name,
           'last_name', c.last_name,
           'customer_status', c.customer_status::text,
           'customer_type', c.customer_type::text,
           'dob', c.dob,
           'ssn', c.ssn,
           'gender', c.gender,
           'title', c.title,
           'salutation', c.salutation,
           'marital_status', c.marital_status,
           'passport_number', c.passport_number,
           'nationality', c.nationality,
           'birth_country_name', bc.country_name,
           'birth_city_name', bct.city_name,
           'birth_citystate_name', bcs.region_name,
           'tax_id', c.tax_id
         )
    INTO v_customer
  FROM digitalbanking.customer_info c
  LEFT JOIN digitalbanking.country bc ON bc.id = c.birth_country
  LEFT JOIN digitalbanking.city    bct ON bct.id = c.birth_city
  LEFT JOIN digitalbanking.region  bcs ON bcs.id = c.birth_citystate
  WHERE c.id = p_customer_id;

  -- contacts array
  SELECT coalesce(jsonb_agg(jsonb_build_object(
           'contactType', cc.contact_type::text,
           'value',       cc.contact_value,
           'primary',     cc.is_primary,
           'verified',    cc.is_verified
         ) ORDER BY cc.is_primary DESC, cc.id), '[]'::jsonb)
    INTO v_contacts
  FROM digitalbanking.customer_contact cc
  WHERE cc.customer_id = p_customer_id
    AND cc.is_deleted = FALSE;

  -- addresses array
  SELECT coalesce(jsonb_agg(jsonb_build_object(
           'addressType', ca.address_type::text,
           'line1',       ca.line1,
           'line2',       ca.line2,
           'postalCode',  ca.postal_code,
           'cityName',    ci.city_name,
           'regionName',  rg.region_name,
           'countryName', co.country_name,
           'primary',     ca.is_primary
         ) ORDER BY ca.is_primary DESC, ca.id), '[]'::jsonb)
    INTO v_addresses
  FROM digitalbanking.customer_address ca
  LEFT JOIN digitalbanking.city    ci ON ci.id = ca.city_id
  LEFT JOIN digitalbanking.region  rg ON rg.id = ca.region_id
  LEFT JOIN digitalbanking.country co ON co.id = ca.country_id
  WHERE ca.customer_id = p_customer_id
    AND ca.is_deleted = FALSE;

  p_json := jsonb_build_object(
              'customer',  v_customer,
              'contacts',  v_contacts,
              'addresses', v_addresses
            )::text;
END;
$$;


CREATE OR REPLACE FUNCTION digitalbanking.get_customer_details(p_customer_id BIGINT)
RETURNS TEXT
AS $$
DECLARE
    v_json TEXT;
BEGIN
    CALL digitalbanking.get_customer_details_json(p_customer_id, v_json);
    RETURN v_json;
END;
$$ LANGUAGE plpgsql;