## To install the application

```
npm install
```

The code will install all dependencies required.

## To create the administration database 

```
npm run database <sqlserver | postgres> -- -sch=<SCHEMA name>
```

run the script in your database UI to set up the system.

## to create database connections

Firstly, run the data connectors Web App with the following commands
```
npm run start
```

Users can use the following to create the database connection

1) POST /apis/connect/SQLServer or.
2) POST /apis/connect/Postgres to create the connection

The connection name will be used by the entity CRUD creation.


## To generate the database entities CRUD.

develop will first need to create the database connection in the previous section

Next, run the following
```
npm run update <create table sql(s)> [-t=<connection name@table view name>] -d=<sqlserver | postgres> -o=<your entities file name> -new
```

The create table script should be created by pgadmin (for postgres DB) or SQL Server Management Studio (for SQL server)

developer can also use -t=<connection name@table view name> to create the readonly APIs.

The output file will be stored in the <./source/entities> folder.

The entities will be defaulted to bind with the default administration database.

Developers can change the connection by amending the following line in the created file.
```
const driver = <your connection name>
```

Finally import the created file generated ar "./source/entities/

e.g. if your filename generated is test.ts, the import statement should be as of the following.
```
import `./test`
```

After any change in the source code. developer will need to run
```
npm run build
```

It will compile the source code with the new configuration

Developer can run 
```
npm run start
```

to create the database proxy for the application.

## To map your database to Orion Data Model

...... to be written
