module.exports = {
  // بيئة الاختبار
  testEnvironment: 'node',
  
  // مجلدات الاختبار
  testMatch: [
    '**/__tests__/**/*.js',
    '**/?(*.)+(spec|test).js'
  ],
  
  // مجلدات يتم تجاهلها
  testPathIgnorePatterns: [
    '/node_modules/',
    '/uploads/',
    '/database/',
    '/logs/'
  ],
  
  // مجلدات التغطية
  collectCoverageFrom: [
    '**/*.js',
    '!**/node_modules/**',
    '!**/uploads/**',
    '!**/database/**',
    '!**/logs/**',
    '!**/coverage/**',
    '!**/*.config.js',
    '!**/index.js'
  ],
  
  // إعدادات التغطية
  coverageDirectory: 'coverage',
  coverageReporters: ['text', 'lcov', 'html'],
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 70,
      lines: 70,
      statements: 70
    }
  },
  
  // إعدادات الاختبار
  setupFilesAfterEnv: ['<rootDir>/tests/setup.js'],
  testTimeout: 10000,
  
  // إعدادات إضافية
  verbose: true,
  clearMocks: true,
  restoreMocks: true,
  
  // متغيرات البيئة للاختبار
  setupFiles: ['<rootDir>/tests/env.js']
};