FROM nginx:alpine

# 定义环境变量
# 留续订间隔
ENV RENEW_INTERVAL="86400"

# 安装certbot并创建日志目录（仍需提前创建目录，避免写入失败）
RUN apk add --no-cache \
    certbot \
    certbot-nginx \
    bash \
    tzdata \
    && mkdir -p /var/log/certbot \
    && rm -rf /var/cache/apk/*

# 创建证书续订脚本（在脚本内定义日志文件路径变量）
RUN cat > /usr/local/bin/certbot-renew.sh << 'EOF'
#!/bin/sh
# 脚本内定义日志文件路径变量（可直接修改此处调整日志路径）
CERTBOT_LOG_FILE="/var/log/certbot/certbot-renew.log"
# 双重保障：检查并创建日志目录
mkdir -p /var/log/certbot

while true; do
  # 引用脚本内的变量进行日志写入
  certbot renew --verbosity 2 --post-hook "nginx -s reload" >> ${CERTBOT_LOG_FILE} 2>&1
  echo "$(date): Certbot renew check completed" >> ${CERTBOT_LOG_FILE}
  sleep $(( RANDOM % 1800 + ${RENEW_INTERVAL} ))
done
EOF \
    && chmod +x /usr/local/bin/certbot-renew.sh

# 设置工作目录
WORKDIR /usr/share/nginx/html

# 暴露端口
EXPOSE 80 443

# 启动服务
CMD ["/bin/sh", "-c", "/usr/local/bin/certbot-renew.sh & nginx -g 'daemon off;'"]