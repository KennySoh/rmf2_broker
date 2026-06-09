# Use the SQL Server 2019 image from Microsoft
FROM mcr.microsoft.com/mssql/server

# Set environment variables
ENV ACCEPT_EULA=Y
ENV SA_PASSWORD=1q2w3e4r!@#$

# Create a directory for the initialization script
WORKDIR /home
COPY init.sql /home

RUN /opt/mssql/bin/sqlservr --accept-eula & sleep 10 \
    && /opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P 1q2w3e4r!@#$ -i /home/init.sql \
    && pkill sqlservr 
# Start SQL Server and run the initialization script after a 30-second delay


