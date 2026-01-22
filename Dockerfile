FROM alpine
ENV VERSION="1.22.0"

# Install Binaries
RUN apk update \
    && apk add git bash wget gcc pcre perl zlib \
    zlib-dev make autoconf g++ pcre-dev openssl-dev

# Create Folders
RUN mkdir -p /var/lib/nginx/ \
    && mkdir -p /usr/local/nginx/logs \
    && mkdir -p /usr/local/nginx/sbin \
    && mkdir -p /usr/local/nginx/conf \
    && mkdir -p /modules


#Copy plugins
COPY modules /modules

#Unzip content
RUN unzip /modules/echo-nginx-module-0.63.zip -d /var/lib/nginx/ \
    && unzip /modules/form-input-nginx-module-0.12.zip -d /var/lib/nginx/ \
    && unzip /modules/headers-more-nginx-module-0.37.zip -d /var/lib/nginx/ \
    && unzip /modules/nginx-sorted-querystring-module-0.3.zip -d /var/lib/nginx/ \
    && unzip /modules/ngx_devel_kit-0.3.3.zip -d /var/lib/nginx/ \
    && unzip /modules/ngx_http_redis-0.3.8.zip -d /var/lib/nginx/ \
    && unzip /modules/redis2-nginx-module-0.15.zip -d /var/lib/nginx/ \
    && unzip /modules/set-misc-nginx-module-0.33.zip                                                                                                                               -d /var/lib/nginx/ \
    && unzip /modules/srcache-nginx-module-0.33.zip -d /var/lib/nginx/

#Download Nginx Version \
RUN wget http://nginx.org/download/nginx-$VERSION.tar.gz \
        && tar xzf nginx-$VERSION.tar.gz \
        && rm -f nginx-$VERSION.tar.gz

RUN cd nginx-$VERSION  \
    && ./configure \
    --add-module=/var/lib/nginx/ngx_http_redis-0.3.8 \
    --add-module=/var/lib/nginx/echo-nginx-module-0.63 \
    --add-module=/var/lib/nginx/redis2-nginx-module-0.15 \
    --add-module=/var/lib/nginx/srcache-nginx-module-0.33 \
    --add-module=/var/lib/nginx/ngx_devel_kit-0.3.3 \
    --add-module=/var/lib/nginx/set-misc-nginx-module-0.33                                                                                                                               \
    --add-module=/var/lib/nginx/nginx-sorted-querystring-module-0.3 \
    --add-module=/var/lib/nginx/form-input-nginx-module-0.12 \
    --add-module=/var/lib/nginx/headers-more-nginx-module-0.37 \
    --sbin-path=/usr/local/nginx/sbin/ \
    --conf-path=/usr/local/nginx/conf/nginx.conf \
    --error-log-path=/usr/local/nginx/logs/error.log \
    --http-log-path=/usr/local/nginx/logs/access.log \
    --with-http_v2_module \
    --with-http_ssl_module \
    --with-http_realip_module \
    && make -j2 \
    && make install



COPY nginx.conf /usr/local/nginx/conf/nginx.conf

ENV PATH="$PATH:/usr/local/nginx/sbin"

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
