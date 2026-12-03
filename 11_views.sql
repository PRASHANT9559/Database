-- ============================================================================
-- 11_views.sql
-- VIEW master_profile_360 — convenience 360-degree profile over indian_user_master.
-- ============================================================================

-- VIEW: master_profile_360 (Convenience View — All 7 Categories)

-- ============================================================================



CREATE VIEW IF NOT EXISTS master_profile_360 AS

SELECT

    user_uid,

    full_name,

    father_name,

    mother_name,

    spouse_name,

    dob,

    gender,

    primary_mobile,

    alt_mobile,

    whatsapp_number,

    telecom_operator,

    telecom_circle,

    primary_email,

    alt_email,

    house_building,

    street_locality,

    landmark,

    village_city,

    district,

    state,

    pincode,

    latitude,

    longitude,

    aadhaar_id,

    pan_number,

    voter_epic_no,

    driving_license_no,

    passport_no,

    uan_epfo_no,

    abha_health_id,

    instagram_id,

    facebook_url,

    twitter_x_handle,

    linkedin_url,

    telegram_username,

    device_model,

    device_os,

    last_known_ip,

    upi_handles,

    bank_name,

    ifsc_code,

    gstin_number,

    income_bracket,

    qualification,

    occupation_role,

    company_organization,

    vehicle_rc_numbers,

    data_sources,

    updated_at

FROM indian_user_master;



-- ============================================================================
