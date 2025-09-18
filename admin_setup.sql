-- Setup untuk tabel admin

-- Drop tabel jika sudah ada
DROP TABLE IF EXISTS public.admins CASCADE;

-- Buat tabel admin
CREATE TABLE IF NOT EXISTS public.admins (
    id UUID PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    username TEXT NOT NULL UNIQUE,
    is_super BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS pada tabel admin
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;

-- Buat RLS policies untuk tabel admin
-- Admin dapat melihat semua admin
CREATE POLICY "Admins can view all admins" ON public.admins
    FOR SELECT USING (auth.uid() IN (SELECT id FROM public.admins));

-- Semua user yang terautentikasi dapat mengecek email admin untuk reset password
CREATE POLICY "Authenticated users can check admin emails" ON public.admins
    FOR SELECT USING (auth.uid() IS NOT NULL);

-- Super admin dapat menambah, mengubah, dan menghapus admin
CREATE POLICY "Super admins can insert admins" ON public.admins
    FOR INSERT WITH CHECK (auth.uid() IN (SELECT id FROM public.admins WHERE is_super = true));

CREATE POLICY "Super admins can update admins" ON public.admins
    FOR UPDATE USING (auth.uid() IN (SELECT id FROM public.admins WHERE is_super = true));

CREATE POLICY "Super admins can delete admins" ON public.admins
    FOR DELETE USING (auth.uid() IN (SELECT id FROM public.admins WHERE is_super = true));

-- Tambahkan super admin pertama (ganti dengan nilai yang sesuai)
INSERT INTO public.admins (id, name, email, username, is_super)
VALUES 
    ('00000000-0000-0000-0000-000000000000', 'Super Admin', 'admin@sipintar.com', 'superadmin', true)
ON CONFLICT (email) DO NOTHING;

-- Berikan akses admin untuk mengelola menu_makanan
CREATE POLICY "Admins can insert menu_makanan" ON public.menu_makanan
    FOR INSERT WITH CHECK (auth.uid() IN (SELECT id FROM public.admins));

CREATE POLICY "Admins can update menu_makanan" ON public.menu_makanan
    FOR UPDATE USING (auth.uid() IN (SELECT id FROM public.admins));

CREATE POLICY "Admins can delete menu_makanan" ON public.menu_makanan
    FOR DELETE USING (auth.uid() IN (SELECT id FROM public.admins));