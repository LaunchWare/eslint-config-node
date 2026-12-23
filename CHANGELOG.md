# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- The release workflow runs the tests and lint before it creates the GitHub release and publishes to npm. A failing test or lint stops the run, so nothing is released.
- The release workflow builds and publishes with Node 26, the current LTS. The development Node version is managed by mise (`mise.toml`) instead of the asdf `.tool-versions` file.
