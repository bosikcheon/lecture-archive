-- 행복천 교안 서재 전용 초기 스키마. 기존 카드뉴스 자료를 수정하지 않습니다.
begin;
create table public.la_subjects (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 category text not null check (category in ('프로그램','교육','교양','시사','소설','시나리오','기타')),
 name text not null check (length(trim(name)) between 1 and 120),
 created_at timestamptz not null default now(),
 unique(id,owner_id), unique(owner_id,category,name)
);
create table public.la_lectures (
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
 unique(id,owner_id),
 foreign key(subject_id,owner_id) references public.la_subjects(id,owner_id) on delete restrict
);
create table public.la_attachments (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 lecture_id uuid not null,
 name text not null,
 path text not null unique,
 mime_type text not null default 'application/octet-stream',
 size_bytes bigint not null check(size_bytes between 0 and 52428800),
 created_at timestamptz not null default now(),
 foreign key(lecture_id,owner_id) references public.la_lectures(id,owner_id) on delete cascade,
 check(split_part(path,'/',1)=owner_id::text and split_part(path,'/',2)=lecture_id::text)
);
create index la_subject_owner_idx on public.la_subjects(owner_id);
create index la_lecture_owner_subject_idx on public.la_lectures(owner_id,subject_id);
create index la_lecture_owner_updated_idx on public.la_lectures(owner_id,updated_at desc);
create index la_attachment_owner_idx on public.la_attachments(owner_id,lecture_id);
alter table public.la_subjects enable row level security;
alter table public.la_lectures enable row level security;
alter table public.la_attachments enable row level security;
revoke all on public.la_subjects,public.la_lectures,public.la_attachments from anon;
grant select,insert,update,delete on public.la_subjects,public.la_lectures,public.la_attachments to authenticated;
create policy "la own subjects" on public.la_subjects for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy "la own lectures" on public.la_lectures for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy "la own attachments" on public.la_attachments for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
insert into storage.buckets(id,name,public,file_size_limit) values ('la-lecture-files','la-lecture-files',false,52428800);
create policy "la files select own" on storage.objects for select to authenticated using (bucket_id='la-lecture-files' and (storage.foldername(name))[1]=(select auth.uid()::text));
create policy "la files insert own" on storage.objects for insert to authenticated with check (bucket_id='la-lecture-files' and (storage.foldername(name))[1]=(select auth.uid()::text) and exists (select 1 from public.la_lectures l where l.owner_id=(select auth.uid()) and l.id::text=(storage.foldername(name))[2]));
create policy "la files delete own" on storage.objects for delete to authenticated using (bucket_id='la-lecture-files' and (storage.foldername(name))[1]=(select auth.uid()::text));
commit;
