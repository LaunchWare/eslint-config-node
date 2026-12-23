# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- The release workflow runs the tests and lint before it publishes to npm and creates the GitHub release. A failing test or lint stops the run, so nothing is released.
- The release workflow builds and publishes with Node 26, the current LTS. The development Node version is managed by mise (`mise.toml`) instead of the asdf `.tool-versions` file.
- The release workflow creates the GitHub release after publishing to npm. A failed publish no longer leaves a GitHub release for a version that is not on npm.
- Releases are published through npm's trusted publishing instead of a stored token. npm shows which commit and workflow built each version.
- The release workflow runs only on `main`, and publishes from a separate job that runs no code from other packages.
