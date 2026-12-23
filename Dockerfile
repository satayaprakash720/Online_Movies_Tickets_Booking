# Online Movie Ticket Booking - runs on Tomcat 10.1 (Jakarta EE) + JDK 21
FROM tomcat:10.1-jdk21-temurin-jammy

# Render (and most PaaS providers) inject the port to listen on via $PORT.
# JAVA_OPTS keeps memory usage inside Render's 512 MB free instance limit.
ENV PORT=8080 \
    JAVA_OPTS="-Xms128m -Xmx320m -XX:MaxMetaspaceSize=128m"

# Remove the default Tomcat sample apps (ROOT, docs, examples, manager).
RUN rm -rf /usr/local/tomcat/webapps/*

# Deploy this web application at the root context ("/") with its JSPs and JARs.
COPY src/main/webapp/ /usr/local/tomcat/webapps/ROOT/

# Eclipse compiles Java classes into build/classes (not committed to Git), so
# the Docker image must compile the servlets/filters/DAOs into WEB-INF/classes.
COPY src/main/java/ /tmp/src/
RUN mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
    && javac -encoding UTF-8 \
        -cp "/usr/local/tomcat/lib/*:/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*" \
        -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
        $(find /tmp/src -name '*.java') \
    && rm -rf /tmp/src

# Entrypoint rewrites Tomcat's HTTP connector port to $PORT at container start.
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/docker-entrypoint.sh \
    && chmod +x /usr/local/bin/docker-entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["catalina.sh", "run"]
