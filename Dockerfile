# Stage 1: Build WAR with Maven & Java 17
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app

COPY pom.xml .
RUN mvn dependency:go-offline -B

COPY src ./src
RUN mvn clean package -B -DskipTests

# Stage 2: Run on Apache Tomcat 10.1 with Java 17
FROM tomcat:10.1-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=builder /app/target/jewellery-shop.war /usr/local/tomcat/webapps/ROOT.war

# Render provides the port to listen on via $PORT. start.sh binds Tomcat to it and
# disables Tomcat's shutdown port (8005), which Render's port scan was hitting
# ("Invalid shutdown command [HEAD / HTTP/1.1]" in the logs).
COPY start.sh /usr/local/bin/start.sh
RUN sed -i 's/\r$//' /usr/local/bin/start.sh && chmod +x /usr/local/bin/start.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/usr/local/bin/start.sh"]
