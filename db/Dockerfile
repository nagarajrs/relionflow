FROM postgres:15-alpine

# Copy initialization scripts
COPY db/init.sql /docker-entrypoint-initdb.d/01-init.sql
COPY db/schema.sql /docker-entrypoint-initdb.d/02-schema.sql

# Ensure proper permissions
RUN chmod 644 /docker-entrypoint-initdb.d/*.sql
