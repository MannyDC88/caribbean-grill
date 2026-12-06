-- Caribbean Grill & Taps: database setup (step 1, live orders)
-- Run once in Supabase: SQL Editor -> New query -> paste -> Run.
--
-- Who can do what:
--   Guests at a table (anon key, not signed in): read the menu, send an order or a server call. Nothing else.
--   Staff (signed in with a Supabase account you create): see tickets and change their status.
-- Prices are never taken from the browser: the database looks up each item's price
-- and works out the total itself, so a guest can't edit the page to pay $0.01.

-- 1. Menu ---------------------------------------------------------------
create table public.menu_items (
  id         text primary key,
  category   text not null,
  name       text not null,
  description text not null default '',
  price      numeric(8,2) not null check (price >= 0),
  tags       text[] not null default '{}',
  sort       int not null default 0,
  available  boolean not null default true
);

alter table public.menu_items enable row level security;
revoke all on public.menu_items from anon, authenticated;
grant select on public.menu_items to anon, authenticated;
create policy "anyone can read the menu" on public.menu_items
  for select to anon, authenticated using (true);
grant update (price, available, description) on public.menu_items to authenticated;
create policy "staff can edit menu" on public.menu_items
  for update to authenticated using (true) with check (true);

insert into public.menu_items (id, category, name, description, price, tags, sort) values
  ('jerk-wings', 'starters', 'Jerk Wings', 'Ten wings rubbed in scotch bonnet and allspice, smoked then charred, with cooling lime crema.', 15.99, '{sig,spicy,smoked}', 0),
  ('coconut-shrimp', 'starters', 'Coconut Shrimp', 'Crispy coconut-crusted shrimp with a sweet mango-chili dip.', 14.99, '{}', 1),
  ('conch-fritters', 'starters', 'Conch Fritters', 'Golden fritters packed with conch and peppers, key lime aioli.', 13.99, '{sig}', 2),
  ('tostones-and-mojo', 'starters', 'Tostones & Mojo', 'Twice-fried green plantains with garlicky citrus mojo.', 8.99, '{veg}', 3),
  ('beef-patties', 'starters', 'Beef Patties', 'Two flaky Jamaican-style patties with spiced beef.', 9.99, '{spicy}', 4),
  ('plantain-chips-and-salsa', 'starters', 'Plantain Chips & Salsa', 'Thin plantain chips with fresh mango-pineapple salsa.', 7.99, '{veg}', 5),
  ('mango-avocado-salad', 'bowls', 'Mango Avocado Salad', 'Greens, mango, avocado, red onion, toasted coconut, passion fruit vinaigrette.', 12.99, '{veg,new}', 6),
  ('jerk-chicken-bowl', 'bowls', 'Jerk Chicken Bowl', 'Jerk chicken over rice and peas with pickled onion and sweet plantains.', 15.99, '{spicy}', 7),
  ('cuban-sandwich', 'hand', 'Cuban Sandwich', 'Roast pork, ham, Swiss, pickles and mustard, pressed on Cuban bread.', 14.99, '{sig}', 8),
  ('mahi-mahi-tacos', 'hand', 'Mahi Mahi Tacos', 'Grilled mahi, cabbage slaw, mango salsa and chipotle crema. Three tacos.', 16.99, '{}', 9),
  ('jerk-chicken-tacos', 'hand', 'Jerk Chicken Tacos', 'Pulled jerk chicken, pineapple pico, cilantro. Three tacos.', 14.99, '{spicy}', 10),
  ('island-smash-burger', 'hand', 'Island Smash Burger', 'Double smash patty, pepper jack, grilled pineapple, jerk mayo, brioche.', 16.99, '{new}', 11),
  ('oxtail-stew', 'mains', 'Oxtail Stew', 'Slow-braised oxtail with butter beans, rice and peas, sweet plantains.', 26.99, '{sig}', 12),
  ('ropa-vieja', 'mains', 'Ropa Vieja', 'Shredded beef in tomato sofrito with white rice and black beans.', 21.99, '{}', 13),
  ('curry-goat', 'mains', 'Curry Goat', 'Tender goat in island curry with roti and rice.', 23.99, '{spicy}', 14),
  ('snapper-escovitch', 'mains', 'Snapper Escovitch', 'Whole fried snapper under pickled peppers and onions, festival bread.', 27.99, '{spicy}', 15),
  ('shrimp-mofongo', 'mains', 'Shrimp Mofongo', 'Garlic mashed plantain mound with shrimp in creole sauce.', 22.99, '{new}', 16),
  ('jerk-half-chicken', 'mains', 'Jerk Half Chicken', 'Pimento-wood smoked half chicken with rice and peas and slaw.', 19.99, '{smoked,spicy}', 17),
  ('churrasco', 'mains', 'Churrasco', 'Grilled skirt steak with chimichurri, yuca fries and maduros.', 29.99, '{smoked}', 18),
  ('rice-and-peas', 'sides', 'Rice & Peas', 'Coconut rice with kidney beans and thyme.', 4.99, '{veg}', 19),
  ('sweet-plantains', 'sides', 'Sweet Plantains', 'Caramelized maduros.', 4.99, '{veg}', 20),
  ('yuca-fries', 'sides', 'Yuca Fries', 'Crispy yuca with garlic mojo dip.', 5.99, '{veg}', 21),
  ('black-beans', 'sides', 'Black Beans', 'Slow-simmered Cuban black beans.', 3.99, '{veg}', 22),
  ('rum-cake', 'sweets', 'Rum Cake', 'Warm dark rum cake with vanilla ice cream.', 8.99, '{sig}', 23),
  ('tres-leches', 'sweets', 'Tres Leches', 'Soaked sponge cake, whipped cream, cinnamon.', 7.99, '{}', 24),
  ('flan', 'sweets', 'Flan', 'Classic caramel custard.', 6.99, '{veg}', 25),
  ('coconut-ice-cream', 'sweets', 'Coconut Ice Cream', 'Two scoops served in a coconut shell.', 6.99, '{veg}', 26),
  ('rum-punch', 'drinks', 'Rum Punch', 'House rum, pineapple, orange, grenadine, nutmeg.', 11.00, '{sig}', 27),
  ('mojito', 'drinks', 'Mojito', 'White rum, fresh mint, lime, a splash of soda.', 11.00, '{}', 28),
  ('pina-colada', 'drinks', 'Piña Colada', 'Rum, coconut cream and pineapple, blended.', 12.00, '{}', 29),
  ('island-lager-on-tap', 'drinks', 'Island Lager on Tap', 'Crisp, light draft lager. 16 oz.', 7.00, '{}', 30),
  ('sorrel', 'drinks', 'Sorrel', 'Chilled hibiscus, ginger and spice. No alcohol.', 5.00, '{veg}', 31),
  ('passion-fruit-juice', 'drinks', 'Passion Fruit Juice', 'Fresh-squeezed, lightly sweetened.', 5.00, '{veg}', 32),
  ('cafecito', 'drinks', 'Cafecito', 'Sweet Cuban espresso shot.', 3.00, '{veg}', 33);

-- 2. Tickets (orders and server calls) -----------------------------------
create table public.tickets (
  id         uuid primary key default gen_random_uuid(),
  kind       text not null check (kind in ('order', 'call')),
  table_no   int  not null check (table_no between 1 and 200),
  lines      jsonb not null default '[]'::jsonb
             check (jsonb_typeof(lines) = 'array' and jsonb_array_length(lines) <= 40),
  note       text check (char_length(note) <= 300),
  total      numeric(8,2) not null default 0,
  status     text not null default 'new' check (status in ('new', 'kitchen', 'done')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Guests send only {id, q} per line. This trigger replaces each line with the
-- real name and price from menu_items, adds 7% tax, and forces status/time.
create or replace function public.price_ticket() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  item jsonb;
  m    record;
  qty  int;
  priced jsonb := '[]'::jsonb;
  sub  numeric := 0;
begin
  new.status := 'new';
  new.created_at := now();
  new.updated_at := now();
  if new.kind = 'call' then
    new.lines := '[]'::jsonb; new.note := null; new.total := 0;
    return new;
  end if;
  if jsonb_array_length(new.lines) = 0 then
    raise exception 'order has no items';
  end if;
  for item in select value from jsonb_array_elements(new.lines) loop
    select id, name, price into m from menu_items
      where id = item->>'id' and available;
    if not found then raise exception 'unknown or unavailable item: %', item->>'id'; end if;
    qty := (item->>'q')::int;
    if qty is null or qty < 1 or qty > 20 then raise exception 'bad quantity for %', m.id; end if;
    priced := priced || jsonb_build_object('id', m.id, 'name', m.name, 'price', m.price, 'q', qty);
    sub := sub + m.price * qty;
  end loop;
  new.lines := priced;
  new.total := round(sub * 1.07, 2);
  return new;
end $$;

create trigger tickets_price before insert on public.tickets
  for each row execute function public.price_ticket();

create or replace function public.touch_ticket() returns trigger
language plpgsql set search_path = public as $$
begin new.updated_at := now(); return new; end $$;

create trigger tickets_touch before update on public.tickets
  for each row execute function public.touch_ticket();

alter table public.tickets enable row level security;
revoke all on public.tickets from anon, authenticated;

-- Guests: insert only, and only these columns (id, total, status and times come from the database).
-- The page must insert without asking for the row back (supabase-js .insert() with no .select()).
grant insert (kind, table_no, lines, note) on public.tickets to anon;
create policy "tables can send tickets" on public.tickets
  for insert to anon with check (true);

-- Staff: read everything, change only the status.
grant select on public.tickets to authenticated;
grant update (status) on public.tickets to authenticated;
create policy "staff can read tickets" on public.tickets
  for select to authenticated using (true);
create policy "staff can update status" on public.tickets
  for update to authenticated using (true) with check (true);

-- 3. Live updates for the server view ------------------------------------
alter publication supabase_realtime add table public.tickets;

-- Known demo limits (fine for a prototype, fix before a real restaurant):
--   * Any guest could send many fake tickets; add rate limiting or a per-table code later.
--   * Any signed-in account counts as staff; fine while you are the only account.
--   * Tax is fixed at 7% in price_ticket().
