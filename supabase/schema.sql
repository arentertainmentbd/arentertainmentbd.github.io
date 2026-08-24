create extension if not exists pgcrypto;

create table if not exists public.categories (
  id text primary key,
  name text not null,
  slug text not null unique,
  description text not null default '',
  image text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.jerseys (
  id text primary key,
  name text not null,
  slug text not null unique,
  category_id text not null references public.categories(id) on delete cascade,
  description text not null default '',
  images jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.categories enable row level security;
alter table public.jerseys enable row level security;

drop policy if exists "Anyone can read categories" on public.categories;
create policy "Anyone can read categories"
  on public.categories for select
  using (true);

drop policy if exists "Authenticated users can manage categories" on public.categories;
create policy "Authenticated users can manage categories"
  on public.categories for all to authenticated
  using (true)
  with check (true);

drop policy if exists "Anyone can read jerseys" on public.jerseys;
create policy "Anyone can read jerseys"
  on public.jerseys for select
  using (true);

drop policy if exists "Authenticated users can manage jerseys" on public.jerseys;
create policy "Authenticated users can manage jerseys"
  on public.jerseys for all to authenticated
  using (true)
  with check (true);

create or replace function public.set_jersey_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists jerseys_set_updated_at on public.jerseys;
create trigger jerseys_set_updated_at
before update on public.jerseys
for each row execute function public.set_jersey_updated_at();

do $$
begin
  alter publication supabase_realtime add table public.categories;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.jerseys;
exception when duplicate_object then null;
end $$;

insert into public.categories (id, name, slug, description, image, created_at)
values
  ('cat-cricket', 'Cricket Jersey', 'cricket-jersey', 'Explore Cricket Jersey Designs crafted for teams and clubs.', 'https://images.pexels.com/photos/30497263/pexels-photo-30497263.jpeg?auto=compress&cs=tinysrgb&dpr=2&h=900&w=1200', now()),
  ('cat-football', 'Football Jersey', 'football-jersey', 'Explore Football Jersey Designs built for pace and power.', 'https://images.pexels.com/photos/35905601/pexels-photo-35905601.jpeg?auto=compress&cs=tinysrgb&dpr=2&h=900&w=1200', now()),
  ('cat-badminton', 'Badminton Jersey', 'badminton-jersey', 'Explore Badminton Jersey Designs made for agility and comfort.', 'https://images.pexels.com/photos/8007405/pexels-photo-8007405.jpeg?auto=compress&cs=tinysrgb&dpr=2&h=900&w=1200', now())
on conflict (id) do update set
  name = excluded.name,
  slug = excluded.slug,
  description = excluded.description,
  image = excluded.image;

insert into public.jerseys (id, name, slug, category_id, description, images, created_at, updated_at)
values
  ('jersey-cricket-1', 'Royal Strike Cricket Jersey', 'royal-strike-cricket-jersey', 'cat-cricket', 'A bold blue and gold design featuring dynamic diagonal striping, built for teams who play to win. Breathable fabric panels and a modern crew collar complete the look.', jsonb_build_array(jsonb_build_object('id','jersey-cricket-1-front','url','/images/jerseys/cricket-1.jpg','type','front','alt','Royal Strike Cricket Jersey — front view','order',0), jsonb_build_object('id','jersey-cricket-1-back','url','/images/jerseys/cricket-1.jpg','type','back','alt','Royal Strike Cricket Jersey — back view','order',1), jsonb_build_object('id','jersey-cricket-1-collar','url','/images/jerseys/cricket-1.jpg','type','collar','alt','Royal Strike Cricket Jersey — collar view','order',2), jsonb_build_object('id','jersey-cricket-1-sleeve','url','/images/jerseys/cricket-1.jpg','type','sleeve','alt','Royal Strike Cricket Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-cricket-1-swing','url','/images/jerseys/cricket-1.jpg','type','swing','alt','Royal Strike Cricket Jersey — swing view','order',4)), now(), now()),
  ('jersey-cricket-2', 'Blaze Cricket Jersey', 'blaze-cricket-jersey', 'cat-cricket', 'Sharp red and black angular graphics give this jersey an aggressive, competitive edge. Designed with a comfortable v-neck collar and raglan sleeves.', jsonb_build_array(jsonb_build_object('id','jersey-cricket-2-front','url','/images/jerseys/cricket-2.jpg','type','front','alt','Blaze Cricket Jersey — front view','order',0), jsonb_build_object('id','jersey-cricket-2-back','url','/images/jerseys/cricket-2.jpg','type','back','alt','Blaze Cricket Jersey — back view','order',1), jsonb_build_object('id','jersey-cricket-2-collar','url','/images/jerseys/cricket-2.jpg','type','collar','alt','Blaze Cricket Jersey — collar view','order',2), jsonb_build_object('id','jersey-cricket-2-sleeve','url','/images/jerseys/cricket-2.jpg','type','sleeve','alt','Blaze Cricket Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-cricket-2-swing','url','/images/jerseys/cricket-2.jpg','type','swing','alt','Blaze Cricket Jersey — swing view','order',4)), now(), now()),
  ('jersey-cricket-3', 'Champion Cricket Jersey', 'champion-cricket-jersey', 'cat-cricket', 'A vibrant blue-to-red gradient with clean white accents. Built for clubs that want a fresh, modern identity on the field.', jsonb_build_array(jsonb_build_object('id','jersey-cricket-3-front','url','/images/jerseys/cricket-3.jpg','type','front','alt','Champion Cricket Jersey — front view','order',0), jsonb_build_object('id','jersey-cricket-3-back','url','/images/jerseys/cricket-3.jpg','type','back','alt','Champion Cricket Jersey — back view','order',1), jsonb_build_object('id','jersey-cricket-3-collar','url','/images/jerseys/cricket-3.jpg','type','collar','alt','Champion Cricket Jersey — collar view','order',2), jsonb_build_object('id','jersey-cricket-3-sleeve','url','/images/jerseys/cricket-3.jpg','type','sleeve','alt','Champion Cricket Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-cricket-3-swing','url','/images/jerseys/cricket-3.jpg','type','swing','alt','Champion Cricket Jersey — swing view','order',4)), now(), now()),
  ('jersey-football-1', 'Thunder Strike FC Jersey', 'thunder-strike-fc-jersey', 'cat-football', 'Classic red and white vertical stripes with a crest placement built for club pride. A timeless design for football clubs and academies.', jsonb_build_array(jsonb_build_object('id','jersey-football-1-front','url','/images/jerseys/football-1.jpg','type','front','alt','Thunder Strike FC Jersey — front view','order',0), jsonb_build_object('id','jersey-football-1-back','url','/images/jerseys/football-1.jpg','type','back','alt','Thunder Strike FC Jersey — back view','order',1), jsonb_build_object('id','jersey-football-1-collar','url','/images/jerseys/football-1.jpg','type','collar','alt','Thunder Strike FC Jersey — collar view','order',2), jsonb_build_object('id','jersey-football-1-sleeve','url','/images/jerseys/football-1.jpg','type','sleeve','alt','Thunder Strike FC Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-football-1-swing','url','/images/jerseys/football-1.jpg','type','swing','alt','Thunder Strike FC Jersey — swing view','order',4)), now(), now()),
  ('jersey-football-2', 'Victory Blue FC Jersey', 'victory-blue-fc-jersey', 'cat-football', 'A sharp diagonal blue and white sash design paired with a modern polo collar — made for teams that stand out on the pitch.', jsonb_build_array(jsonb_build_object('id','jersey-football-2-front','url','/images/jerseys/football-2.jpg','type','front','alt','Victory Blue FC Jersey — front view','order',0), jsonb_build_object('id','jersey-football-2-back','url','/images/jerseys/football-2.jpg','type','back','alt','Victory Blue FC Jersey — back view','order',1), jsonb_build_object('id','jersey-football-2-collar','url','/images/jerseys/football-2.jpg','type','collar','alt','Victory Blue FC Jersey — collar view','order',2), jsonb_build_object('id','jersey-football-2-sleeve','url','/images/jerseys/football-2.jpg','type','sleeve','alt','Victory Blue FC Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-football-2-swing','url','/images/jerseys/football-2.jpg','type','swing','alt','Victory Blue FC Jersey — swing view','order',4)), now(), now()),
  ('jersey-football-3', 'Phoenix FC Jersey', 'phoenix-fc-jersey', 'cat-football', 'Bold lightning graphics over a deep black base with fierce red highlights. Designed for teams with an aggressive playing style.', jsonb_build_array(jsonb_build_object('id','jersey-football-3-front','url','/images/jerseys/football-3.jpg','type','front','alt','Phoenix FC Jersey — front view','order',0), jsonb_build_object('id','jersey-football-3-back','url','/images/jerseys/football-3.jpg','type','back','alt','Phoenix FC Jersey — back view','order',1), jsonb_build_object('id','jersey-football-3-collar','url','/images/jerseys/football-3.jpg','type','collar','alt','Phoenix FC Jersey — collar view','order',2), jsonb_build_object('id','jersey-football-3-sleeve','url','/images/jerseys/football-3.jpg','type','sleeve','alt','Phoenix FC Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-football-3-swing','url','/images/jerseys/football-3.jpg','type','swing','alt','Phoenix FC Jersey — swing view','order',4)), now(), now()),
  ('jersey-badminton-1', 'Ace Badminton Jersey', 'ace-badminton-jersey', 'cat-badminton', 'Lightweight white and blue paneling engineered for maximum breathability and freedom of movement on the court.', jsonb_build_array(jsonb_build_object('id','jersey-badminton-1-front','url','/images/jerseys/badminton-1.jpg','type','front','alt','Ace Badminton Jersey — front view','order',0), jsonb_build_object('id','jersey-badminton-1-back','url','/images/jerseys/badminton-1.jpg','type','back','alt','Ace Badminton Jersey — back view','order',1), jsonb_build_object('id','jersey-badminton-1-collar','url','/images/jerseys/badminton-1.jpg','type','collar','alt','Ace Badminton Jersey — collar view','order',2), jsonb_build_object('id','jersey-badminton-1-sleeve','url','/images/jerseys/badminton-1.jpg','type','sleeve','alt','Ace Badminton Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-badminton-1-swing','url','/images/jerseys/badminton-1.jpg','type','swing','alt','Ace Badminton Jersey — swing view','order',4)), now(), now()),
  ('jersey-badminton-2', 'Smash Pro Badminton Jersey', 'smash-pro-badminton-jersey', 'cat-badminton', 'A striking red gradient fade with crisp white accents. Designed for players who want a bold court presence.', jsonb_build_array(jsonb_build_object('id','jersey-badminton-2-front','url','/images/jerseys/badminton-2.jpg','type','front','alt','Smash Pro Badminton Jersey — front view','order',0), jsonb_build_object('id','jersey-badminton-2-back','url','/images/jerseys/badminton-2.jpg','type','back','alt','Smash Pro Badminton Jersey — back view','order',1), jsonb_build_object('id','jersey-badminton-2-collar','url','/images/jerseys/badminton-2.jpg','type','collar','alt','Smash Pro Badminton Jersey — collar view','order',2), jsonb_build_object('id','jersey-badminton-2-sleeve','url','/images/jerseys/badminton-2.jpg','type','sleeve','alt','Smash Pro Badminton Jersey — sleeve view','order',3), jsonb_build_object('id','jersey-badminton-2-swing','url','/images/jerseys/badminton-2.jpg','type','swing','alt','Smash Pro Badminton Jersey — swing view','order',4)), now(), now()),
  ('jersey-badminton-3', 'Rally Badminton Jersey', 'rally-badminton-jersey', 'cat-badminton', 'Geometric blue and red triangle patterning with white trim, balancing a sporty look with clean, professional styling.', jsonb_build_array(jsonb_build_object('id','jersey-badminton-3-front','url','/images/jerseys/badminton-3.jpg','type','front','alt','Rally Badminton Jersey — front view','order',0), jsonb_build_object('id','jersey-badminton-3-back','url','/images/jerseys/badminton-3.jpg','type','back','alt','Rally Badminton Jersey — back view','order',1), jsonb_build_object('id','jersey-badminton-3-collar','url','/images/jerseys/badminton-3.jpg','type','collar','alt','Rally Badminton Jersey — collar view','order',2), jsonb_build_object('id','jersey-badminton-3-sleeve','url','/images/jerseys/badminton-3.jpg','type','sleeve','alt','Rally Badminton Jersey — swing view','order',3), jsonb_build_object('id','jersey-badminton-3-swing','url','/images/jerseys/badminton-3.jpg','type','swing','alt','Rally Badminton Jersey — swing view','order',4)), now(), now())
on conflict (id) do update set
  name = excluded.name,
  slug = excluded.slug,
  category_id = excluded.category_id,
  description = excluded.description,
  images = excluded.images,
  updated_at = now();
