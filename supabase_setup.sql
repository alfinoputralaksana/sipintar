-- Database Setup for Sipintar App
-- Run this SQL in your Supabase SQL Editor

-- Drop existing tables if they exist
DROP TABLE IF EXISTS public.users CASCADE;
DROP TABLE IF EXISTS public.menu_makanan CASCADE;
DROP TABLE IF EXISTS public.favorites CASCADE;
DROP TABLE IF EXISTS public.history CASCADE;

-- Create users table based on register form fields
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    school TEXT NOT NULL,
    username TEXT NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create menu_makanan table (Master data makanan)
CREATE TABLE IF NOT EXISTS public.menu_makanan (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    nama_makanan TEXT NOT NULL,
    foto TEXT,
    deskripsi_menu TEXT,
    komposisi TEXT,
    berat_g DECIMAL(10,2),
    energi_kkal DECIMAL(10,2),
    protein_gram DECIMAL(10,2),
    lemak_gram DECIMAL(10,2),
    karbohidrat_gram DECIMAL(10,2),
    gula_gram DECIMAL(10,2),
    natrium_mg DECIMAL(10,2),
    serat_gram DECIMAL(10,2),
    zat_besi_mg DECIMAL(10,2),
    kalsium_mg DECIMAL(10,2),
    -- Skor zat gizi untuk penilaian kualitas
    skor_zat_gizi INTEGER DEFAULT 0,
    -- Nutrisi dalam persentase (untuk rekomendasi)
    protein_persen INTEGER DEFAULT 0,
    lemak_persen INTEGER DEFAULT 0,
    gula_persen INTEGER DEFAULT 0,
    garam_persen INTEGER DEFAULT 0,
    serat_persen INTEGER DEFAULT 0,
    zat_besi_persen INTEGER DEFAULT 0,
    kalsium_persen INTEGER DEFAULT 0,
    -- Metadata
    kategori TEXT DEFAULT 'makanan',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create storage bucket for images
INSERT INTO storage.buckets (id, name, public) 
VALUES ('images', 'images', true)
ON CONFLICT (id) DO NOTHING;

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_makanan ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for users table
-- Allow users to insert their own profile during registration
CREATE POLICY "Users can insert their own profile during registration" ON public.users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Allow users to view their own profile
CREATE POLICY "Users can view their own profile" ON public.users
    FOR SELECT USING (auth.uid() = id);

-- Allow users to update their own profile
CREATE POLICY "Users can update their own profile" ON public.users
    FOR UPDATE USING (auth.uid() = id);
    
-- Allow users to view profiles by username (for login)
CREATE POLICY "Users can view profiles by username" ON public.users
    FOR SELECT USING (true);

-- Create RLS policies for menu_makanan table
CREATE POLICY "Everyone can view menu makanan" ON public.menu_makanan
    FOR SELECT USING (true);

-- Create favorites table
CREATE TABLE IF NOT EXISTS public.favorites (
    id SERIAL PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    food_id UUID NOT NULL,
    food_name TEXT NOT NULL,
    image_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create history table
CREATE TABLE IF NOT EXISTS public.history (
    id SERIAL PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    food_id UUID NOT NULL,
    food_name TEXT NOT NULL,
    image_url TEXT,
    activity_type TEXT NOT NULL, -- 'view', 'favorite', 'unfavorite', etc.
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS on favorites and history tables
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.history ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for favorites table
-- Allow users to insert their own favorites
CREATE POLICY "Users can insert their own favorites" ON public.favorites
    FOR INSERT WITH CHECK (auth.uid()::text = user_id::text);

-- Allow users to view their own favorites
CREATE POLICY "Users can view their own favorites" ON public.favorites
    FOR SELECT USING (auth.uid()::text = user_id::text);

-- Allow users to delete their own favorites
CREATE POLICY "Users can delete their own favorites" ON public.favorites
    FOR DELETE USING (auth.uid()::text = user_id::text);

-- Create RLS policies for history table
-- Allow users to insert their own history
CREATE POLICY "Users can insert their own history" ON public.history
    FOR INSERT WITH CHECK (auth.uid()::text = user_id::text);

-- Allow users to view their own history
CREATE POLICY "Users can view their own history" ON public.history
    FOR SELECT USING (auth.uid()::text = user_id::text);

-- Allow users to delete their own history
CREATE POLICY "Users can delete their own history" ON public.history
    FOR DELETE USING (auth.uid()::text = user_id::text);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_users_username ON public.users(username);
CREATE INDEX IF NOT EXISTS idx_menu_makanan_nama ON public.menu_makanan(nama_makanan);
CREATE INDEX IF NOT EXISTS idx_menu_makanan_kategori ON public.menu_makanan(kategori);
CREATE INDEX IF NOT EXISTS idx_menu_makanan_is_active ON public.menu_makanan(is_active);
CREATE INDEX IF NOT EXISTS idx_favorites_user_id ON public.favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_food_id ON public.favorites(food_id);
CREATE INDEX IF NOT EXISTS idx_history_user_id ON public.history(user_id);
CREATE INDEX IF NOT EXISTS idx_history_food_id ON public.history(food_id);
CREATE INDEX IF NOT EXISTS idx_history_activity_type ON public.history(activity_type);
CREATE INDEX IF NOT EXISTS idx_history_created_at ON public.history(created_at);