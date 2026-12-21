-- MOSAIC public gallery schema
create table if not exists public.artworks (
  id uuid primary key default gen_random_uuid(),
  caption text not null default 'Untitled creation' check (char_length(caption) <= 60),
  prompt text not null check (char_length(prompt) <= 160),
  design jsonb not null,
  created_at timestamptz not null default now(),
  constraint artwork_design_object check (jsonb_typeof(design) = 'object'),
  constraint artwork_shapes_array check (
    jsonb_typeof(design->'shapes') = 'array'
    and jsonb_array_length(design->'shapes') between 1 and 100
  )
);

alter table public.artworks enable row level security;
grant select, insert on public.artworks to anon, authenticated;

create policy "Anyone can view published artworks"
  on public.artworks for select to anon, authenticated
  using (true);

create policy "Anyone can publish an artwork"
  on public.artworks for insert to anon, authenticated
  with check (
    char_length(caption) <= 60
    and char_length(prompt) <= 160
    and jsonb_typeof(design) = 'object'
    and jsonb_typeof(design->'shapes') = 'array'
    and jsonb_array_length(design->'shapes') between 1 and 100
  );

-- Public gallery is read-only after publishing. No public UPDATE or DELETE grants/policies.
