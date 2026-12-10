
-- Matemáticas 360: esquema inicial
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text,
  phone text,
  role text not null default 'guardian'
    check (role in ('guardian','tutor')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, full_name, email, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''), new.email, 'guardian')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  guardian_id uuid not null references public.profiles(id),
  full_name text not null,
  school_level text,
  grade text,
  created_at timestamptz not null default now()
);

create table if not exists public.tutor_availability (
  id uuid primary key default gen_random_uuid(),
  tutor_id uuid not null references public.profiles(id),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  is_available boolean not null default true,
  check (ends_at > starts_at)
);

create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  guardian_id uuid not null references public.profiles(id),
  student_id uuid not null references public.students(id),
  tutor_id uuid references public.profiles(id),
  subject text not null,
  modality text not null check (modality in ('virtual','in_person')),
  scheduled_at timestamptz not null,
  duration_minutes integer not null default 40 check (duration_minutes >= 40),
  price numeric(10,2) not null default 10.00 check (price >= 10.00),
  status text not null default 'pending'
    check (status in ('pending','confirmed','completed','cancelled')),
  meeting_link text,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid not null unique references public.appointments(id),
  guardian_id uuid not null references public.profiles(id),
  amount numeric(10,2) not null check (amount >= 10.00),
  method text not null check (method in ('bank_transfer','card')),
  status text not null default 'pending'
    check (status in ('pending','approved','rejected')),
  reference text,
  provider_payment_id text,
  created_at timestamptz not null default now()
);

create table if not exists public.learning_notes (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid references public.appointments(id),
  student_id uuid not null references public.students(id),
  tutor_id uuid not null references public.profiles(id),
  note text not null,
  created_at timestamptz not null default now()
);

create index if not exists students_guardian_idx on public.students(guardian_id);
create index if not exists appointments_guardian_idx on public.appointments(guardian_id);
create index if not exists appointments_student_idx on public.appointments(student_id);
create index if not exists availability_tutor_idx on public.tutor_availability(tutor_id);

alter table public.profiles enable row level security;
alter table public.students enable row level security;
alter table public.tutor_availability enable row level security;
alter table public.appointments enable row level security;
alter table public.payments enable row level security;
alter table public.learning_notes enable row level security;

create policy "profile_read_self" on public.profiles for select to authenticated
using (id = auth.uid());
create policy "profile_update_self" on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid());

create policy "student_read_guardian" on public.students for select to authenticated
using (guardian_id = auth.uid());
create policy "student_insert_guardian" on public.students for insert to authenticated
with check (guardian_id = auth.uid());
create policy "student_update_guardian" on public.students for update to authenticated
using (guardian_id = auth.uid()) with check (guardian_id = auth.uid());
create policy "student_delete_guardian" on public.students for delete to authenticated
using (guardian_id = auth.uid());

create policy "availability_read_authenticated" on public.tutor_availability for select to authenticated
using (is_available = true);

create policy "appointment_read_guardian" on public.appointments for select to authenticated
using (guardian_id = auth.uid());
create policy "appointment_insert_guardian" on public.appointments for insert to authenticated
with check (
  guardian_id = auth.uid()
  and exists (
    select 1 from public.students s
    where s.id = student_id and s.guardian_id = auth.uid()
  )
);

create policy "payment_read_guardian" on public.payments for select to authenticated
using (guardian_id = auth.uid());
create policy "payment_insert_guardian" on public.payments for insert to authenticated
with check (
  guardian_id = auth.uid()
  and exists (
    select 1 from public.appointments a
    where a.id = appointment_id
      and a.guardian_id = auth.uid()
      and a.price = amount
  )
);

create policy "learning_notes_read_guardian" on public.learning_notes for select to authenticated
using (
  exists (
    select 1 from public.students s
    where s.id = student_id and s.guardian_id = auth.uid()
  )
);
