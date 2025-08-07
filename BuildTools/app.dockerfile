FROM debian:latest as base_img

SHELL [ "/bin/bash", "-c" ]

RUN apt-get update \
    && apt-get install -y \
    vim curl bash lsb-release gnupg apache2 supervisor inotify-tools

RUN echo "deb https://packages.sury.org/php/ $(lsb_release -sc) main" | tee -a /etc/apt/sources.list.d/php.list \
    && curl https://packages.sury.org/php/apt.gpg | apt-key add - \
    && apt-get update -qq

FROM base_img as php84_img
ARG PHP_VERSION=8.4
RUN apt-get update \
    && apt-get install -y php${PHP_VERSION} \
    php${PHP_VERSION}-mysql php${PHP_VERSION}-bcmath php${PHP_VERSION}-bz2 \
    php${PHP_VERSION}-curl php${PHP_VERSION}-dba php${PHP_VERSION}-dom \
    php${PHP_VERSION}-gd php${PHP_VERSION}-gmp php${PHP_VERSION}-intl \
    php${PHP_VERSION}-ldap php${PHP_VERSION}-mbstring php${PHP_VERSION}-simplexml \
    php${PHP_VERSION}-soap php${PHP_VERSION}-sqlite3 php${PHP_VERSION}-tidy \
    php${PHP_VERSION}-xml php${PHP_VERSION}-xmlreader php${PHP_VERSION}-xmlwriter \
    php${PHP_VERSION}-xsl php${PHP_VERSION}-zip

RUN a2enmod php${PHP_VERSION} rewrite

FROM base_img as php74_img
ARG PHP_VERSION=7.4
RUN apt-get update \
    && apt-get install -y php${PHP_VERSION} \
    php${PHP_VERSION}-mysql php${PHP_VERSION}-bcmath php${PHP_VERSION}-bz2 \
    php${PHP_VERSION}-curl php${PHP_VERSION}-dba php${PHP_VERSION}-dom \
    php${PHP_VERSION}-gd php${PHP_VERSION}-gmp php${PHP_VERSION}-intl \
    php${PHP_VERSION}-ldap php${PHP_VERSION}-mbstring php${PHP_VERSION}-simplexml \
    php${PHP_VERSION}-soap php${PHP_VERSION}-sqlite3 php${PHP_VERSION}-tidy \
    php${PHP_VERSION}-xml php${PHP_VERSION}-xmlreader php${PHP_VERSION}-xmlwriter \
    php${PHP_VERSION}-xsl php${PHP_VERSION}-zip

RUN a2enmod php${PHP_VERSION} rewrite

FROM php84_img
COPY ./BuildTools/supervisord/supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY ./BuildTools/apache2/000-default.conf /etc/apache2/sites-available/

WORKDIR /kunden/homepages/40/d940559763/htdocs/.opcache
WORKDIR /homepages/40/d940559763/htdocs/clickandbuilds/ClearviewMemorials
#RUN chmod www-data:www-data /homepages/40/d940559763/htdocs/clickandbuilds/ClearviewMemorials

#RUN echo 'db602233487.db.1and1.com  waog_db' >> /etc/hosts
RUN apt-get install default-mysql-client -y

CMD [ "/usr/bin/supervisord", "-c", "/etc/supervisor/supervisord.conf" ]