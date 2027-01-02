
-- ============================================
-- EventSathy - Initial Database Schema
-- PostgreSQL
-- ============================================

BEGIN;

-- 1. USERS
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash TEXT NOT NULL,

    platform_role VARCHAR(30) NOT NULL DEFAULT 'user'
        CHECK (platform_role IN ('user', 'platform_admin')),

    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'suspended')),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX users_email_unique
ON users (LOWER(email));


-- 2. ORGANIZATIONS
CREATE TABLE organizations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    slug VARCHAR(220) NOT NULL UNIQUE,
    description TEXT,

    organization_type VARCHAR(40) NOT NULL DEFAULT 'other'
        CHECK (
            organization_type IN (
                'college',
                'school',
                'club',
                'nonprofit',
                'concert_organizer',
                'other'
            )
        ),

    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (
            status IN ('pending', 'approved', 'rejected', 'suspended')
        ),

    created_by UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- 3. ORGANIZATION MEMBERSHIPS
CREATE TABLE organization_memberships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organization_id UUID NOT NULL
        REFERENCES organizations(id) ON DELETE CASCADE,

    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,

    role VARCHAR(30) NOT NULL DEFAULT 'member'
        CHECK (
            role IN (
                'organization_admin',
                'event_manager',
                'member'
            )
        ),

    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'invited', 'suspended')),

    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organization_id, user_id)
);

CREATE INDEX organization_memberships_user_idx
ON organization_memberships(user_id);


-- 4. CLUBS
CREATE TABLE clubs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organization_id UUID NOT NULL
        REFERENCES organizations(id) ON DELETE CASCADE,

    name VARCHAR(200) NOT NULL,
    slug VARCHAR(220) NOT NULL,
    description TEXT,

    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'archived')),

    created_by UUID NOT NULL
        REFERENCES users(id) ON DELETE RESTRICT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organization_id, slug),
    UNIQUE (id, organization_id)
);


-- 5. CLUB MEMBERS
CREATE TABLE club_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    club_id UUID NOT NULL
        REFERENCES clubs(id) ON DELETE CASCADE,

    user_id UUID NOT NULL
        REFERENCES users(id) ON DELETE CASCADE,

    role VARCHAR(30) NOT NULL DEFAULT 'member'
        CHECK (role IN ('club_admin', 'organizer', 'member')),

    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'invited', 'suspended')),

    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (club_id, user_id)
);

CREATE INDEX club_members_user_idx
ON club_members(user_id);


-- 6. EVENTS
CREATE TABLE events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    organization_id UUID NOT NULL
        REFERENCES organizations(id) ON DELETE CASCADE,

    club_id UUID,

    created_by UUID NOT NULL
        REFERENCES users(id) ON DELETE RESTRICT,

    title VARCHAR(250) NOT NULL,
    slug VARCHAR(270) NOT NULL,
    description TEXT,

    event_type VARCHAR(50) NOT NULL DEFAULT 'general',

    venue VARCHAR(300),

    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ NOT NULL,
    registration_deadline TIMESTAMPTZ,

    capacity INTEGER CHECK (capacity IS NULL OR capacity > 0),

    visibility VARCHAR(20) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'private')),

    status VARCHAR(20) NOT NULL DEFAULT 'draft'
        CHECK (
            status IN (
                'draft',
                'published',
                'cancelled',
                'completed'
            )
        ),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organization_id, slug),

    CHECK (ends_at > starts_at),

    CHECK (
        registration_deadline IS NULL
        OR registration_deadline <= starts_at
    ),

    -- Ensures an event's club belongs to the same organization.
    CONSTRAINT events_club_same_org_fk
        FOREIGN KEY (club_id, organization_id)
        REFERENCES clubs(id, organization_id)
);

CREATE INDEX events_organization_idx
ON events(organization_id);

CREATE INDEX events_status_start_idx
ON events(status, starts_at);

CREATE INDEX events_club_idx
ON events(club_id);

COMMIT;
