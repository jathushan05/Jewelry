#!/bin/sh
# Bind Tomcat to Render's $PORT and disable the shutdown port.
PORT="${PORT:-8080}"
sed -i "s/port=\"8080\"/port=\"${PORT}\"/; s/<Server port=\"8005\"/<Server port=\"-1\"/" /usr/local/tomcat/conf/server.xml
exec catalina.sh run
