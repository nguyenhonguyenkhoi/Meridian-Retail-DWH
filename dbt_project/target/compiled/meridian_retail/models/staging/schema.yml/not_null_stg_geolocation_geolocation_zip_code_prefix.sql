
    
    



select geolocation_zip_code_prefix
from "meridian_dwh"."silver"."stg_geolocation"
where geolocation_zip_code_prefix is null


