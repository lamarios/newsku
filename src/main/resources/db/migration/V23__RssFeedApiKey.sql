-- standard keys are created by the user, rss keys are managed by the app to serve the user's RSS feed
alter table api_keys
    add column type varchar(20) not null default 'standard';

-- only set for rss keys, so the feed URL can be shown again to the user
alter table api_keys
    add column plain_key varchar(255) null;

-- a user has at most one RSS feed key
create unique index api_keys_user_rss_idx on api_keys (user_id) where type = 'rss';
