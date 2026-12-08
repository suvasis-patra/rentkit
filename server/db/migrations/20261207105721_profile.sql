-- migrate:up
CREATE TABLE profiles(
       id TEXT PRIMARY KEY REFERENCES "user"(id) ON DELETE CASCADE,
       profile_name TEXT NOT NULL,
       profile_image_url TEXT,

       profile_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
       profile_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE profile_roles(
      profile_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
      profile_role TEXT NOT NULL CHECK(
            profile_role IN ('customer','vendor','admin')
      ),
      profile_role_created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
      PRIMARY KEY(profile_id,profile_role)
);

CREATE TRIGGER set_updated_at_profiles
    BEFORE UPDATE ON profiles
    FOR EACH ROW
    EXECUTE FUNCTION trigger_set_updated_at();    

-- migrate:down

