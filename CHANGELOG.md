# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- The gem's scaffolding: `ComicBookSource`, scripts, RSpec and RuboCop
- `ComicBookSource::Item`: one comic book file a source has: its stable `id`, `title`, and what else the source knows: `cover_url`, `file_size`, `format`, such as "cbz", `number`, `publisher`, `series` and `year`
