// Konfigurasi Project Supabase piket-kelas
// Terhubung langsung ke Project: ilpjhjctmhcamkuomsyp
const SUPABASE_URL = "https://ilpjhjctmhcamkuomsyp.supabase.co";
const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlscGpoamN0bWhjYW1rdW9tc3lwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODgxMzQxNTUsImV4cCI6MjEwMzcxMDE1NX0.EOgSiTQEvZWTASx09Oqc2U4XOzSb_ErYd0Ahd4fqJYU";

// Inisialisasi Klien Resmi Supabase
const supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
