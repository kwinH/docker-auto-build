FROM nginx:alpine

# 安装certbot
RUN apk add --no-cache certbot

# 创建证书续订脚本
RUN echo '#!/bin/sh\n\
while true; do\n\
  certbot renew --quiet --post-hook "nginx -s reload"\n\
  sleep 86400\n\
done' > /usr/local/bin/certbot-renew.sh && \
    chmod +x /usr/local/bin/certbot-renew.sh

# 设置工作目录
WORKDIR /usr/share/nginx/html

# 暴露端口
EXPOSE 80 443

# 启动nginx和证书续订服务
CMD ["/bin/sh", "-c", "/usr/local/bin/certbot-renew.sh & nginx -g 'daemon off;'"]