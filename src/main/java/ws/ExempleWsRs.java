
package ws;

import javax.ws.rs.GET;
import javax.ws.rs.Path;
import javax.ws.rs.PathParam;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;

@Path("/bonjour")
public class ExempleWsRs {

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public String direBonjour() {
        return "Bonjour mes eudiants!!!";
    }

    @GET
    @Path("/{montant}")
    @Produces(MediaType.APPLICATION_JSON)
    public String changeEuroToDh(@PathParam("montant") double mt) {
		double res = mt * 11.40;
        return String.valueOf(res);

    }
}
