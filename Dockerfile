# Stage 1: Build WAR with Maven & Java 17
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /app

COPY pom.xml .
RUN mvn dependency:go-offline -B

COPY src ./src
RUN mvn clean package -B

# Stage 2: Run on Apache Tomcat 10.1 with Java 17
FROM tomcat:10.1-jdk17-temurin
RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=builder /app/target/jewellery-shop.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["sh", "-c", "catalina.sh start && tail -F /usr/local/tomcat/logs/localhost.*.log /usr/local/tomcat/logs/catalina.out"]
