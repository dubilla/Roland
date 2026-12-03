FROM ruby:2.7.8-slim-bullseye

RUN printf 'deb http://archive.debian.org/debian bullseye main\ndeb http://archive.debian.org/debian-security bullseye-security main\n' > /etc/apt/sources.list && \
    apt-get -o Acquire::Check-Valid-Until=false update -qq && \
    apt-get install --no-install-recommends -y build-essential libpq-dev nodejs && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV RAILS_ENV=production \
    RACK_ENV=production \
    BUNDLE_WITHOUT="development test" \
    RAILS_SERVE_STATIC_FILES=1

RUN gem install bundler -v 1.17.3
COPY Gemfile Gemfile.lock ./
RUN bundle _1.17.3_ install --jobs 4

COPY . .
RUN SECRET_KEY_BASE=precompile bundle _1.17.3_ exec rake assets:precompile

EXPOSE 3000
CMD ["bundle", "_1.17.3_", "exec", "puma", "-C", "config/puma.rb"]
