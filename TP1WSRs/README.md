# TP1WSRs — students REST service

The backend both mobile applications talk to. It serves the `etudiants`,
`matiere` and `notes` tables of the `db_isi_fta` MySQL database.

## Two service classes

`ws/StudentService.java` is the original JAX-RS resource, mapped at `/stds`.
It targets `javax.ws.rs` and needs a RESTEasy distribution on the classpath,
which Tomcat 10 no longer provides, so it does not run there.

`ws/EtudiantApiServlet.java` is the one the applications use. It is a plain
`jakarta.servlet` class over the same `DaoImpl`, so it runs on Tomcat 10 with
no dependency beyond the JDBC driver already in `WEB-INF/lib`.

## Routes

All under the `/api` mapping:

| Method | Path | Returns |
| --- | --- | --- |
| GET | `/api/etudiants` | every student |
| GET | `/api/etudiants/{id}` | one student |
| POST | `/api/etudiants` | creates, returns the new list |
| PUT | `/api/etudiants/{id}` | updates, returns the new list |
| DELETE | `/api/etudiants/{id}` | deletes, returns the new list |
| GET | `/api/etudiants/{id}/notes` | marks, each with its subject |
| GET | `/api/etudiants/{id}/moyenne` | average weighted by teaching hours |
| GET | `/api/matieres` | every subject |

A student is `{ id, nom, prenom, adresse, telephone }` and a mark is
`{ code, designation, volumeHoraire, note }`.

`DaoImpl.getNotesByStudent` reads only the mark and leaves the subject unset,
so the servlet joins `notes` with `matiere` itself rather than changing the
DAO, which the rest of the coursework depends on.

## Database

```bash
mysql -u root < db_isi_fta-schema.sql
```

That creates the three tables and the two subjects. Student rows are not in
the file — they are names and telephone numbers, which do not belong in a
public repository. Add your own through the applications or with your own
INSERT statements.

Connection settings are at the top of `dao/DaoImpl.java`: `localhost:3306`,
database `DB_ISI_FTA`, user `root`, empty password — the XAMPP defaults.

## Build and deploy

There is no `pom.xml`; this is an Eclipse dynamic web project. To build a WAR
by hand, against a Tomcat 10 installation:

```bash
javac -encoding UTF-8 \
  -cp "$CATALINA_HOME/lib/servlet-api.jar;src/main/webapp/WEB-INF/lib/mysql-connector-j-8.4.0.jar" \
  -d out/WEB-INF/classes \
  src/main/java/dao/*.java src/main/java/ws/EtudiantApiServlet.java

cp -r src/main/webapp/WEB-INF/lib out/WEB-INF/
cd out && jar --create --file "$CATALINA_HOME/webapps/RestProjectForExam.war" .
```

The WAR is named `RestProjectForExam` on purpose: that is the context path
both applications already point at, so nothing needs reconfiguring. Compile
only `EtudiantApiServlet`, not `StudentService` or `ExempleWsRs`, which need
the JAX-RS classes Tomcat 10 does not ship.

Then start Tomcat and MySQL and check it:

```bash
curl http://localhost:8080/RestProjectForExam/api/etudiants
```

## Note for the mobile clients

The servlet sends `Access-Control-Allow-Origin: *`, which the Ionic app needs
when it runs in a browser on another port.

On an Android emulator, `localhost` is the emulated device, not your machine,
so both applications rewrite the host to `10.0.2.2` at runtime. On a physical
device, use the host machine's LAN address instead.
