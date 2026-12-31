create table public.rewind_shelves(
 owner uuid primary key default auth.uid() references auth.users(id) on delete cascade,
 revision bigint not null check (revision>0), changed_at timestamptz not null default now()
);
create table public.rewind_movies(
 owner uuid not null default auth.uid() references public.rewind_shelves(owner) on delete cascade,
 movie_id text not null, film jsonb not null, primary key(owner,movie_id),
 check(jsonb_typeof(film)='object' and film->>'id'=movie_id and jsonb_typeof(film->'logs')='array')
);
alter table public.rewind_shelves enable row level security;
alter table public.rewind_movies enable row level security;
revoke all on public.rewind_shelves,public.rewind_movies from public,anon,authenticated;
grant select,insert,update on public.rewind_shelves to authenticated;
grant select,insert,update,delete on public.rewind_movies to authenticated;
create policy personal_shelf on public.rewind_shelves for all to authenticated
using ((select auth.uid())=owner) with check ((select auth.uid())=owner);
create policy personal_movies on public.rewind_movies for all to authenticated
using ((select auth.uid())=owner) with check ((select auth.uid())=owner);
create function public.rewind_save(expected bigint, edits jsonb, removed text[]) returns bigint
language plpgsql security invoker set search_path='' as $$
declare u uuid:=auth.uid(); v bigint;
begin
 if u is null or expected is null or jsonb_typeof(edits) is distinct from 'array' then raise exception 'invalid request'; end if;
 if expected=0 then
 insert into public.rewind_shelves(owner,revision) values(u,1) on conflict do nothing returning revision into v;
 else
 update public.rewind_shelves set revision=revision+1,changed_at=now() where owner=u and revision=expected returning revision into v;
 end if;
 if v is null then raise exception 'rewind_conflict'; end if;
 delete from public.rewind_movies where owner=u and movie_id=any(removed);
 insert into public.rewind_movies(owner,movie_id,film)
 select u, value->>'id',value from jsonb_array_elements(edits)
 on conflict(owner,movie_id) do update set film=excluded.film;
 return v;
end $$;
create function public.rewind_load(known bigint) returns jsonb language sql stable security invoker set search_path='' as $$
 select jsonb_build_object('rev',coalesce(s.revision,0),'items',
 case when s.revision is not null and s.revision<>known then
 coalesce((select jsonb_agg(m.film order by m.movie_id) from public.rewind_movies m where m.owner=auth.uid()),'[]'::jsonb) end)
 from (select auth.uid() as id) a left join public.rewind_shelves s on s.owner=a.id where a.id is not null
$$;
revoke execute on function public.rewind_save(bigint,jsonb,text[]),public.rewind_load(bigint) from public,anon;
grant execute on function public.rewind_save(bigint,jsonb,text[]),public.rewind_load(bigint) to authenticated;
