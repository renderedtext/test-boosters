ARG RUBY_VERSION=3.3
FROM ruby:${RUBY_VERSION}-slim

WORKDIR /app

ENV BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_APP_CONFIG=/usr/local/bundle

RUN if grep -qs bullseye /etc/apt/sources.list; then \
      printf '%s\n' \
        'deb http://archive.debian.org/debian bullseye main' \
        'deb http://archive.debian.org/debian bullseye-updates main' \
        'deb http://archive.debian.org/debian-security bullseye-security main' \
        > /etc/apt/sources.list; \
    fi \
  && apt-get update \
  && apt-get install --no-install-recommends -y build-essential git \
  && rm -rf /var/lib/apt/lists/*

ARG BUNDLER_VERSION
RUN if [ -n "$BUNDLER_VERSION" ]; then gem install bundler -v "$BUNDLER_VERSION"; fi

ARG BUNDLE_GEMFILE=Gemfile.docker

COPY . /app

ENV BUNDLE_GEMFILE=/app/${BUNDLE_GEMFILE}

RUN bundle install --jobs 4 --retry 3

CMD ["bundle", "exec", "rspec", "spec/lib"]
