FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
HEALTHCHECK --interval=2s --timeout=2s --retries=3 CMD wget -qO /dev/null http://127.0.0.1/ || exit 1
COPY site /usr/share/nginx/html
