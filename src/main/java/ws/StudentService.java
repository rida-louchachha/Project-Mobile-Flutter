package ws;

import dao.DaoImpl;
import dao.IDao;
import dao.Student;
import javax.ws.rs.*;
import javax.ws.rs.core.MediaType;
import java.util.List;

@Path("/stds")
public class StudentService {

    private IDao d = new DaoImpl();

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> getAllStudents() {
        return d.getAllStudent();
    }

    @GET
    @Path("/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public Student getStudentById(@PathParam("id") int id) {
        return d.getStudentById(id);
    }

    @POST
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> addStudent(Student st) {
        d.AddEtudiant(st);
        return d.getAllStudent();
    }

    @PATCH
    @Path("/{id}")
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> updateStudent(@PathParam("id") int id, Student st) {
        st.setIdStudent(id);
        d.UpdateStudent(st);
        return d.getAllStudent();
    }

    @DELETE
    @Path("/{id}")
    @Produces(MediaType.APPLICATION_JSON)
    public List<Student> deleteStudent(@PathParam("id") int id) {
        Student s = new Student();
        s.setIdStudent(id);
        d.DeleteStudent(s);
        return d.getAllStudent();
    }
}