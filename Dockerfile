FROM nginx:alpine

# 定义环境变量（可通过docker run -e 覆盖，必填项需启动时指定）
    # 证书续订检查间隔（24小时）
ENV RENEW_INTERVAL="86400"
    # certbot日志文件路径
ENV CERTBOT_LOG_FILE="/var/log/certbot/certbot-renew.log"

# 安装certbot并创建日志目录（避免日志文件写入失败）
RUN apk add --no-cache \
    certbot \
    certbot-nginx \
    bash \
    tzdata \
    && mkdir -p /var/log/certbot \
    && rm -rf /var/cache/apk/*

# 创建证书续订脚本（添加文件日志输出，同时输出到控制台）
RUN cat > /usr/local/bin/certbot-renew.sh << 'EOF'
#!/bin/sh
while true; do
  # --verbosity 2 输出详细日志，同时重定向到日志文件（>> 追加写入，2>&1 合并标准错误）
  certbot renew --verbosity 2 --post-hook "nginx -s reload" >> ${CERTBOT_LOG_FILE} 2>&1
  # 可选：添加日志时间戳和分隔符
  echo "$(date): Certbot renew check completed" >> ${CERTBOT_LOG_FILE}
  echo "======================================" >> ${CERTBOT_LOG_FILE}
  sleep $(( RANDOM % 1800 + ${RENEW_INTERVAL} ))
done
EOF
    && chmod +x /usr/local/bin/certbot-renew.sh

# 设置工作目录
WORKDIR /usr/share/nginx/html

# 暴露端口
EXPOSE 80 443

# 启动nginx和证书续订服务
CMD ["/bin/sh", "-c", "/usr/local/bin/certbot-renew.sh & nginx -g 'daemon off;'"]