import js from '@eslint/js'
import tseslint from 'typescript-eslint'
import pluginVue from 'eslint-plugin-vue'
import vueParser from 'vue-eslint-parser'
import prettier from 'eslint-config-prettier'
import globals from 'globals'

export default [
  { ignores: ['dist/**', '**/*.d.ts', '../src/main/resources/static/**'] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  ...pluginVue.configs['flat/recommended'],
  {
    files: ['**/*.vue'],
    languageOptions: {
      parser: vueParser,
      parserOptions: { parser: tseslint.parser, ecmaVersion: 'latest', sourceType: 'module' }
    },
    rules: {
      // 组件同时含 <script setup> 与 <script>（对外导出 API）时声明会跨块合并，属正常写法
      'no-redeclare': 'off'
    }
  },
  {
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'module',
      globals: { ...globals.browser }
    },
    rules: {
      // 单文件组件命名允许单字（HomeView/BatchListView 等已语义化）
      'vue/multi-word-component-names': 'off',
      // 模板属性顺序交给 Prettier，不重复管
      'vue/attributes-order': 'off',
      'vue/no-template-shadow': 'off',
      'vue/max-attributes-per-line': 'off',
      'vue/html-self-closing': 'off',
      'vue/singleline-html-element-content-newline': 'off',
      // TypeScript 已做类型检查，no-undef 会误报类型名（BlobPart 等）
      'no-undef': 'off',
      '@typescript-eslint/no-explicit-any': 'warn',
      '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }]
    }
  },
  prettier
]