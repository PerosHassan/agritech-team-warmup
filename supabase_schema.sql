
-- =====================================================
-- AGRITECH TEAM WARMUP
-- Supabase Database Schema
-- =====================================================

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =====================================================
-- 1. TASKS TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS public.tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    title TEXT NOT NULL,

    description TEXT,

    completed BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =====================================================
-- 2. INDEXES
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_tasks_created_at
ON public.tasks(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_tasks_completed
ON public.tasks(completed);

-- =====================================================
-- 3. ROW LEVEL SECURITY
-- =====================================================

ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- 4. UPDATED_AT FUNCTION
-- =====================================================

CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

-- =====================================================
-- 5. UPDATED_AT TRIGGER
-- =====================================================

DROP TRIGGER IF EXISTS update_tasks_updated_at
ON public.tasks;

CREATE TRIGGER update_tasks_updated_at
BEFORE UPDATE ON public.tasks
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at();

-- =====================================================
-- END OF SCHEMA
-- =====================================================
