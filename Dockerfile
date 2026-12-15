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

# Send localhost context startup stack traces directly to stdout
RUN sed -i 's/org.apache.catalina.core.ContainerBase.\[Catalina\].\[localhost\].handlers = .*/org.apache.catalina.core.ContainerBase.[Catalina].[localhost].handlers = java.util.logging.ConsoleHandler/' /usr/local/tomcat/conf/logging.properties

COPY --from=builder /app/target/jewellery-shop.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]