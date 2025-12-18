FROM nginx:alpine

# 定义环境变量（可通过docker run -e 覆盖，必填项需启动时指定）
    # 证书续订检查间隔（24小时）
ENV RENEW_INTERVAL="86400"

# 安装certbot
RUN apk add --no-cache \
    certbot \
    certbot-nginx \
    bash \
    tzdata \
    && rm -rf /var/cache/apk/*

# 创建证书续订脚本
RUN echo '#!/bin/sh\n\
while true; do\n\
  certbot renew --quiet --post-hook "nginx -s reload"\n\
  sleep $(( RANDOM % 1800 + ${RENEW_INTERVAL} ))\n\
done' > /usr/local/bin/certbot-renew.sh && \
    chmod +x /usr/local/bin/certbot-renew.sh

# 设置工作目录
WORKDIR /usr/share/nginx/html

# 暴露端口
EXPOSE 80 443

# 启动nginx和证书续订服务
CMD ["/bin/sh", "-c", "/usr/local/bin/certbot-renew.sh & nginx -g 'daemon off;'"]