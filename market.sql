-- Research & Market Information: the "Update share prices" button on the Market overview page.
-- Run once in Supabase > SQL Editor > New query, after setup.sql and roles.sql. Safe to run again.
--
-- The button calls refresh_market(). It reads the latest prices from Yahoo Finance and saves them in
-- docs 'market/live', so everyone who has the page open sees them at once.
--   * only signed-in people an Admin has approved (Viewer and above) can run it
--   * at most one update a minute; a second press within the minute returns the prices just saved
--   * prices are delayed quotes (Thai shares about 15 minutes)
--   * market cap = price x the number of shares in the list below; correct the list when a company's share count changes

create extension if not exists http with schema extensions;

create or replace function public.refresh_market() returns jsonb
  language plpgsql security definer set search_path = '' set statement_timeout = '30s' as $$
declare
  old jsonb; saved timestamptz; s record; res record; j jsonb; meta jsonb;
  price numeric; at_ts timestamptz; as_of text; day text; ds jsonb; cs jsonb;
  comps jsonb := '{}'; recs jsonb := '[]'; failed jsonb := '[]'; done int := 0; quotes jsonb; doc jsonb;
begin
  if coalesce(public.my_role(), '') not in ('viewer','contributor','editor','admin') then
    raise exception 'Only approved members can update the prices' using errcode = '42501';
  end if;

  insert into public.docs (collection, id, data, updated_at) values ('market', 'live', '{}', 'epoch')
    on conflict (collection, id) do nothing;
  select data, updated_at into old, saved from public.docs where collection = 'market' and id = 'live' for update;
  if saved > now() - interval '1 minute' and old ? 'companies' then
    return old || jsonb_build_object('fresh', false, 'failed', '[]'::jsonb);
  end if;

  -- one request for all companies; if Yahoo is busy, wait a moment and ask once more
  for attempt in 1..2 loop
    begin
      select r.status, r.content into res from extensions.http((
        'GET', 'https://query1.finance.yahoo.com/v7/finance/spark?range=1mo&interval=1d&symbols='
          || 'CPALL.BK,CPAXT.BK,BJC.BK,NEO.BK,PG,UL,CL,KMB,WMT,TGT,BEI.DE',
        array[extensions.http_header('User-Agent', 'market-shelf/1.0')], null, null)::extensions.http_request) r;
      if res.status = 200 then
        select jsonb_object_agg(q ->> 'symbol', q #> '{response,0}') into quotes
          from jsonb_array_elements(res.content::jsonb #> '{spark,result}') q;
        exit;
      end if;
      raise warning 'refresh_market: Yahoo Finance answered HTTP %', res.status;
    exception when query_canceled then raise;
      when others then raise warning 'refresh_market: %', sqlerrm;
    end;
    if attempt = 1 then perform pg_catalog.pg_sleep(2); end if;
  end loop;
  if quotes is null then
    raise exception 'Yahoo Finance did not answer. Try again in a few minutes.' using errcode = 'P0001';
  end if;

  for s in
    select * from (values
      -- order, ticker, Yahoo symbol, shares (million), money sign, in the company table, in the price cards, name, currency, sector
      (1,  'CPALL', 'CPALL.BK', 8983.1013,  '฿',   true,  true,  'CP All',            'THB', 'retail'),
      (2,  'CPAXT', 'CPAXT.BK', 10427.6621, '฿',   true,  true,  'CP Axtra',          'THB', 'retail'),
      (3,  'BJC',   'BJC.BK',   4007.7968,  '฿',   true,  true,  'Berli Jucker',      'THB', 'both'),
      (4,  'NEO',   'NEO.BK',   300,        '฿',   true,  false, 'NEO Corporate',     'THB', 'care'),
      (5,  'PG',    'PG',       null,       'US$', false, true,  'Procter & Gamble',  'USD', 'care'),
      (6,  'UL',    'UL',       2194.42,    'US$', true,  true,  'Unilever',          'USD', 'care'),
      (7,  'CL',    'CL',       794.97,     'US$', true,  true,  'Colgate-Palmolive', 'USD', 'care'),
      (8,  'KMB',   'KMB',      null,       'US$', false, true,  'Kimberly-Clark',    'USD', 'care'),
      (9,  'WMT',   'WMT',      null,       'US$', false, true,  'Walmart',           'USD', 'retail'),
      (10, 'TGT',   'TGT',      null,       'US$', false, true,  'Target',            'USD', 'retail'),
      (11, 'BEI',   'BEI.DE',   217.96,     '€',   true,  false, 'Beiersdorf',        'EUR', 'care')
    ) as v(n, ticker, symbol, shares, sign, in_table, in_cards, name, currency, sector) order by n
  loop
    begin
      j := quotes -> s.symbol;
      meta := j -> 'meta';
      price := round((meta ->> 'regularMarketPrice')::numeric, 2);
      at_ts := to_timestamp((meta ->> 'regularMarketTime')::bigint);
      if price is null or price <= 0 or at_ts is null or meta ->> 'currency' is distinct from s.currency then
        raise exception 'no usable price';
      end if;
      as_of := to_char(at_ts at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI') || '+00:00';
      day := to_char(at_ts at time zone (meta ->> 'exchangeTimezoneName'), 'YYYY-MM-DD');

      if s.in_cards then
        -- daily closes before the latest trading day, then the latest price for that day
        select jsonb_agg(q.d order by q.d), jsonb_agg(q.c order by q.d) into ds, cs from (
          select to_char(to_timestamp(t.v::text::bigint) at time zone (meta ->> 'exchangeTimezoneName'), 'YYYY-MM-DD') as d,
                 max(round(c.v::text::numeric, 2)) as c
            from jsonb_array_elements(j -> 'timestamp') with ordinality as t(v, i)
            join jsonb_array_elements(j #> '{indicators,quote,0,close}') with ordinality as c(v, i) using (i)
           where jsonb_typeof(c.v) = 'number' group by 1
        ) q where q.d < day;
        if ds is null then raise exception 'no daily closes'; end if;
        recs := recs || jsonb_build_array(jsonb_build_object('ticker', s.ticker, 'name', s.name, 'currency', s.currency,
          'sector', s.sector, 'closes', cs || to_jsonb(price), 'dates', ds || to_jsonb(day), 'asOf', as_of));
      end if;
      if s.in_table then
        comps := comps || jsonb_build_object(s.ticker, jsonb_build_object(
          'price', s.sign || to_char(price, 'FM999,999,990.00'),
          'cap', case when s.currency = 'THB' then to_char(price * s.shares, 'FM999,999,999,990.00') || ' ล้านบาท'
                      else '≈ ' || s.sign || to_char(price * s.shares / 1000, 'FM999,990.00') || ' พันล้าน' end,
          'asOf', as_of));
      end if;
      done := done + 1;
    exception when query_canceled then raise;
      when others then
        -- keep the last saved numbers of this company and carry on with the others
        failed := failed || to_jsonb(s.ticker);
        raise warning 'refresh_market %: %', s.ticker, sqlerrm;
        if s.in_cards then
          recs := recs || coalesce((select jsonb_agg(o) from jsonb_array_elements(coalesce(old #> '{stocks,records}', '[]')) o
            where o ->> 'ticker' = s.ticker), '[]');
        end if;
    end;
  end loop;
  if done = 0 then raise exception 'Yahoo Finance did not answer. Try again in a few minutes.' using errcode = 'P0001'; end if;

  doc := jsonb_build_object(
    'updated', to_char(clock_timestamp() at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI') || '+00:00',
    'source', 'Yahoo Finance (delayed quotes)',
    'companies', coalesce(old -> 'companies', '{}') || comps,
    'stocks', jsonb_build_object('dates', recs #> '{0,dates}', 'source', 'Yahoo Finance (delayed quotes)', 'records', recs));
  update public.docs set data = doc, updated_at = now() where collection = 'market' and id = 'live';
  return doc || jsonb_build_object('fresh', true, 'failed', failed);
end $$;

revoke all on function public.refresh_market() from public, anon;
grant execute on function public.refresh_market() to authenticated;
notify pgrst, 'reload schema';
