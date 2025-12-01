module.exports = {
  content: [
    './app/views/**/*.{erb,haml,html,slim}',
    './app/helpers/**/*.rb',
    './app/assets/stylesheets/**/*.css',
    './app/javascript/**/*.js'
  ],
  theme: {
    extend: {
      typography: {
        DEFAULT: {
          css: {
            color: '#f3f4f6',
            maxWidth: 'none',
            a: {
              color: '#60a5fa',
              '&:hover': {
                color: '#93c5fd',
              },
              textDecoration: 'underline',
            },
            h1: {
              color: '#f3f4f6',
              fontSize: '1.875rem',
              fontWeight: '700',
              marginTop: '1.5rem',
              marginBottom: '1rem',
            },
            h2: {
              color: '#f3f4f6',
              fontSize: '1.5rem',
              fontWeight: '700',
              marginTop: '1.5rem',
              marginBottom: '1rem',
            },
            h3: {
              color: '#f3f4f6',
              fontSize: '1.25rem',
              fontWeight: '600',
              marginTop: '1.5rem',
              marginBottom: '1rem',
            },
            h4: {
              color: '#f3f4f6',
              fontWeight: '600',
            },
            h5: {
              color: '#f3f4f6',
              fontWeight: '600',
            },
            h6: {
              color: '#f3f4f6',
              fontWeight: '600',
            },
            strong: {
              color: '#f3f4f6',
              fontWeight: '600',
            },
            code: {
              color: '#e5e7eb',
              backgroundColor: '#374151',
              paddingLeft: '0.25rem',
              paddingRight: '0.25rem',
              paddingTop: '0.125rem',
              paddingBottom: '0.125rem',
              borderRadius: '0.25rem',
              fontFamily: 'monospace',
            },
            pre: {
              backgroundColor: '#1f2937',
              color: '#e5e7eb',
              padding: '1rem',
              borderRadius: '0.375rem',
              overflowX: 'auto',
            },
            blockquote: {
              color: '#9ca3af',
              borderLeftColor: '#4b5563',
              paddingLeft: '1rem',
              fontStyle: 'normal',
            },
            ol: {
              listStyleType: 'decimal',
              paddingLeft: '1.5rem',
              marginBottom: '1rem',
            },
            ul: {
              listStyleType: 'disc',
              paddingLeft: '1.5rem',
              marginBottom: '1rem',
            },
            li: {
              marginBottom: '0.5rem',
              color: '#f3f4f6',
            },
            p: {
              marginBottom: '1rem',
              color: '#f3f4f6',
            },
            img: {
              maxWidth: '100%',
              height: 'auto',
              margin: '1rem 0',
              borderRadius: '0.375rem',
            },
            table: {
              width: '100%',
              borderCollapse: 'collapse',
              marginBottom: '1rem',
            },
            th: {
              backgroundColor: '#374151',
              padding: '0.5rem',
              borderWidth: '1px',
              borderColor: '#4b5563',
            },
            td: {
              padding: '0.5rem',
              borderWidth: '1px',
              borderColor: '#4b5563',
            },
          },
        },
      },
    },
  },
  plugins: [
    require('@tailwindcss/aspect-ratio'),
    require('@tailwindcss/typography'),
    require('@tailwindcss/forms')
  ],
  darkMode: 'class'
} 