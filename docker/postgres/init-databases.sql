-- Initialize separate databases for Rails and Elixir/Phoenix on the shared PostgreSQL 16 instance
CREATE DATABASE collab_rails_dev;
CREATE DATABASE collab_rails_test;
CREATE DATABASE collab_phoenix_dev;
CREATE DATABASE collab_phoenix_test;
