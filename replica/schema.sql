-- 仮名 PDF Desk のローカルデータベース（SQLite、GRDB.swift で扱う）
-- 置き場所: ~/Library/Containers/<bundle id>/Data/Library/Application Support/PDFDesk/app.sqlite
--
-- 方針:
--   * 注釈・フォームの入力値・配置した署名の「正本」は PDF ファイル自体（PDFKit で書き戻す）。
--     ここに持つのは、ホーム画面やコメント一覧を速く出すための写しと、アプリだけが持つ情報だけ。
--   * 利用者は Mac のログインユーザー1人。サーバーもアカウントもないため owner 列は付けない。
--     アクセス制御は macOS のサンドボックスとファイル権限で行う。
--   * id は UUID の文字列。日時は UTC の ISO-8601 文字列（例 2026-12-04T09:00:00.000Z）。
--   * 外部キーを効かせるため、接続のたびに PRAGMA foreign_keys = ON を実行する。

PRAGMA foreign_keys = ON;

-- 開いたことのある文書（ホーム画面の S01、最近使用・スター付き）
create table documents (
  id              text primary key,                   -- UUID
  bookmark        blob not null,                      -- セキュリティスコープ付きブックマーク（サンドボックス下で開き直すため）
  path_display    text not null,                      -- 表示用のパス。開くときは bookmark を使う
  title           text not null,
  page_count      integer not null check (page_count >= 0),
  file_size       integer not null check (file_size >= 0),
  file_modified_at text not null,                     -- 外部で変更されたかの判定に使う
  content_hash    text,                               -- 先頭と末尾を使った軽いハッシュ。同じファイルの判定用
  is_encrypted    integer not null default 0 check (is_encrypted in (0,1)),
  allows_commenting integer not null default 1 check (allows_commenting in (0,1)),
  allows_form_fill  integer not null default 1 check (allows_form_fill in (0,1)),
  starred         integer not null default 0 check (starred in (0,1)),
  last_opened_at  text not null,
  last_page_index integer not null default 0 check (last_page_index >= 0),
  last_zoom       real,                               -- null なら「幅に合わせる」
  thumbnail_png   blob,                               -- ホーム画面のサムネイル表示用（小さく縮小したもの）
  created_at      text not null,
  updated_at      text not null
);
create index documents_last_opened on documents (last_opened_at desc);
create index documents_starred on documents (starred, last_opened_at desc);
create unique index documents_hash on documents (content_hash) where content_hash is not null;

-- 注釈の写し（コメント一覧 S05 の検索・絞り込み・並べ替えを速くするため）
-- PDF を開いたとき・保存したときに PDF 側から作り直す。正本は PDF。
create table annotation_index (
  id              text primary key,                   -- PDF の注釈の /NM（名前）。なければ作って書き戻す
  document_id     text not null references documents(id) on delete cascade,
  in_reply_to     text,                               -- 返信なら親の /NM（PDF の /IRT に対応）
  page_index      integer not null check (page_index >= 0),
  type            text not null check (type in (
                    'highlight','underline','strikeout','caret','replace',
                    'note','freetext','callout','ink','line','arrow',
                    'square','circle','polygon','polyline','cloud','stamp')),
  author          text,
  contents        text,
  quoted_text     text,                               -- 文字にかける注釈で、対象になっている本文
  color_hex       text check (color_hex is null or color_hex glob '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]'),
  review_status   text not null default 'none'
                    check (review_status in ('none','accepted','rejected','cancelled','completed')),
  resolved        integer not null default 0 check (resolved in (0,1)),
  checked         integer not null default 0 check (checked in (0,1)),
  pdf_modified_at text,                               -- PDF の /M（更新日時）
  pdf_created_at  text,                               -- PDF の /CreationDate（作成日時）
  indexed_at      text not null
);
create index annotation_index_doc_page on annotation_index (document_id, page_index);
create index annotation_index_doc_author on annotation_index (document_id, author);
create index annotation_index_doc_type on annotation_index (document_id, type);
create index annotation_index_doc_status on annotation_index (document_id, review_status, resolved);
create index annotation_index_doc_created on annotation_index (document_id, pdf_created_at);
create index annotation_index_reply on annotation_index (in_reply_to);

-- 既読・未読は利用者ごとの情報なので PDF には書かず、アプリ側に持つ
create table annotation_read_state (
  document_id     text not null references documents(id) on delete cascade,
  annotation_id   text not null,                      -- 注釈の /NM。PDF 側で消えた注釈の行は次の作り直しのときに消す
  read_at         text not null,
  primary key (document_id, annotation_id)
);

-- 保存した署名とイニシャル（S08）
-- 画像の実体はキーチェーンに暗号化して保存し、ここには参照キーだけを持つ
create table signatures (
  id              text primary key,
  kind            text not null check (kind in ('signature','initials')),
  source          text not null check (source in ('typed','drawn','image')),
  keychain_ref    text not null unique,               -- キーチェーン項目の account 名
  typed_text      text,                               -- 入力で作った場合の文字（作り直し用）
  font_name       text,
  aspect_ratio    real not null check (aspect_ratio > 0),
  sort_order      integer not null default 0,
  last_used_at    text,
  created_at      text not null,
  updated_at      text not null,
  check ((source = 'typed') = (typed_text is not null))
);
create index signatures_kind on signatures (kind, sort_order);

-- スタンプ（任意の機能）。自社で作ったデザインだけを使い、Adobe の画像は使わない
create table stamps (
  id              text primary key,
  label           text not null,
  template        text not null,                      -- 例: '承認 {date}' / '{user} {date}'
  color_hex       text not null,
  sort_order      integer not null default 0,
  created_at      text not null,
  updated_at      text not null
);

-- 設定。種類ごとに表を分けず、キーと値だけで持つ
create table preferences (
  key             text primary key,                   -- 例: 'author_name' 'theme' 'single_key_shortcuts' 'default_highlight_color'
  value_json      text not null,
  updated_at      text not null
);
