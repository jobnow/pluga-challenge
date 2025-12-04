FROM ruby:3.3.0

WORKDIR /app

# Install dependencies
RUN apt-get update -qq && \
    apt-get install -y postgresql-client build-essential libpq-dev && \
    rm -rf /var/lib/apt/lists/*

# Install gems
COPY Gemfile ./
COPY Gemfile.lock* ./
RUN bundle install

# Copy application code
COPY . .

# Expose port
EXPOSE 3000

# Start server
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]

