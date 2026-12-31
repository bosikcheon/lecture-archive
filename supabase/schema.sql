-- 행복천 교안 서재: Supabase SQL Editor에서 실행 (새 프로젝트 권장).
-- 기존 동일 이름 테이블의 구조를 변경하거나 데이터를 삭제하지 않습니다.
begin;
create table if not exists public.lecture_subjects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  category text not null check (category in ('프로그램','교육','교양','시사','소설','시나리오','기타')),
  name text not null check (length(trim(name)) between 1 and 120),
  created_at timestamptz not null default now(),
  unique (id, owner_id),
  unique (owner_id, category, name)
);
create table if not exists public.lectures (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  subject_id uuid not null,
  title text not null check (length(trim(title)) between 1 and 200),
  body text not null default '',
  lesson_number integer check (lesson_number between 1 and 9999),
  tags text[] not null default '{}',
  favorite boolean not null default false,
  last_opened_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, owner_id),
  foreign key (subject_id,owner_id) references public.lecture_subjects(id,owner_id) on delete restrict
);
create table if not exists public.lecture_attachments (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  lecture_id uuid not null,
  name text not null,
  path text not null unique,
  mime_type text not null default 'application/octet-stream',
  size_bytes bigint not null check(size_bytes between 0 and 52428800),
  created_at timestamptz not null default now(),
  foreign key (lecture_id,owner_id) references public.lectures(id,owner_id) on delete cascade,
  check (split_part(path,'/',1)=owner_id::text and split_part(path,'/',2)=lecture_id::text)
);
create index if not exists lecture_subject_owner_idx on public.lecture_subjects(owner_id);
create index if not exists lecture_owner_subject_idx on public.lectures(owner_id,subject_id);
create index if not exists lecture_owner_updated_idx on public.lectures(owner_id,updated_at desc);
create index if not exists lecture_attachment_owner_idx on public.lecture_attachments(owner_id,lecture_id);

alter table public.lecture_subjects enable row level security;
alter table public.lectures enable row level security;
alter table public.lecture_attachments enable row level security;
revoke all on public.lecture_subjects,public.lectures,public.lecture_attachments from anon;
grant select, insert, update, delete on public.lecture_subjects,public.lectures,public.lecture_attachments to authenticated;

drop policy if exists "own lecture subjects" on public.lecture_subjects;
create policy "own lecture subjects" on public.lecture_subjects
for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
drop policy if exists "own lectures" on public.lectures;
create policy "own lectures" on public.lectures
for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
drop policy if exists "own lecture attachments" on public.lecture_attachments;
create policy "own lecture attachments" on public.lecture_attachments
for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);

-- 파일은 로그인한 사용자의 UUID/교안 UUID/파일 UUID.확장자 경로에 저장.
insert into storage.buckets (id,name,public,file_size_limit)
values ('lecture-files','lecture-files',false,52428800)
on conflict (id) do update set public=false, file_size_limit=52428800;

drop policy if exists "lecture files select own" on storage.objects;
create policy "lecture files select own" on storage.objects for select to authenticated
using (bucket_id='lecture-files' and (storage.foldername(name))[1]=(select auth.uid()::text));
drop policy if exists "lecture files insert own" on storage.objects;
create policy "lecture files insert own" on storage.objects for insert to authenticated
with check (
 bucket_id='lecture-files' and (storage.foldername(name))[1]=(select auth.uid()::text)
 and exists (select 1 from public.lectures l where l.owner_id=(select auth.uid()) and l.id::text=(storage.foldername(name))[2])
);
drop policy if exists "lecture files delete own" on storage.objects;
create policy "lecture files delete own" on storage.objects for delete to authenticated
using (bucket_id='lecture-files' and (storage.foldername(name))[1]=(select auth.uid()::text));
commit;
