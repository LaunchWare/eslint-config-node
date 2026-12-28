/** @type {import('ts-jest').JestConfigWithTsJest} */
module.exports = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/tests'],
  // These need network access. `pnpm test:install` overrides this setting to run them.
  testPathIgnorePatterns: ['/node_modules/', '<rootDir>/tests/install/'],
  testTimeout: 10000, // Global timeout of 10 seconds
  moduleNameMapper: {
    // If you have path aliases in tsconfig.json, configure them here.
    // For example: '^@/(.*)$': '<rootDir>/src/$1'
  },
  transform: {
    '^.+\\.tsx?$': [
      'ts-jest',
      {
        tsconfig: 'tsconfig.json',
      },
    ],
  },
};
