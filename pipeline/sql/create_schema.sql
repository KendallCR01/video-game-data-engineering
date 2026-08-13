IF NOT EXISTS (

    SELECT *
    FROM sys.schemas
    WHERE name = 'warehouse'

)

BEGIN

    EXEC('CREATE SCHEMA warehouse')

END