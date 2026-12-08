
package fr.example.clientgen;

import java.util.ArrayList;
import java.util.List;
import javax.xml.bind.annotation.XmlAccessType;
import javax.xml.bind.annotation.XmlAccessorType;
import javax.xml.bind.annotation.XmlElement;
import javax.xml.bind.annotation.XmlType;


/**
 * <p>Java class for student complex type.
 * 
 * <p>The following schema fragment specifies the expected content contained within this class.
 * 
 * <pre>
 * &lt;complexType name="student"&gt;
 *   &lt;complexContent&gt;
 *     &lt;restriction base="{http://www.w3.org/2001/XMLSchema}anyType"&gt;
 *       &lt;sequence&gt;
 *         &lt;element name="idStudent" type="{http://www.w3.org/2001/XMLSchema}int"/&gt;
 *         &lt;element name="nomStudent" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/&gt;
 *         &lt;element name="prenomStudent" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/&gt;
 *         &lt;element name="adressStudent" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/&gt;
 *         &lt;element name="telStudent" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/&gt;
 *         &lt;element name="matieres" type="{http://ws/}matiere" maxOccurs="unbounded" minOccurs="0"/&gt;
 *       &lt;/sequence&gt;
 *     &lt;/restriction&gt;
 *   &lt;/complexContent&gt;
 * &lt;/complexType&gt;
 * </pre>
 * 
 * 
 */
@XmlAccessorType(XmlAccessType.FIELD)
@XmlType(name = "student", propOrder = {
    "idStudent",
    "nomStudent",
    "prenomStudent",
    "adressStudent",
    "telStudent",
    "matieres"
})
public class Student {

    protected int idStudent;
    protected String nomStudent;
    protected String prenomStudent;
    protected String adressStudent;
    protected String telStudent;
    @XmlElement(nillable = true)
    protected List<Matiere> matieres;

    /**
     * Gets the value of the idStudent property.
     * 
     */
    public int getIdStudent() {
        return idStudent;
    }

    /**
     * Sets the value of the idStudent property.
     * 
     */
    public void setIdStudent(int value) {
        this.idStudent = value;
    }

    /**
     * Gets the value of the nomStudent property.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getNomStudent() {
        return nomStudent;
    }

    /**
     * Sets the value of the nomStudent property.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setNomStudent(String value) {
        this.nomStudent = value;
    }

    /**
     * Gets the value of the prenomStudent property.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getPrenomStudent() {
        return prenomStudent;
    }

    /**
     * Sets the value of the prenomStudent property.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setPrenomStudent(String value) {
        this.prenomStudent = value;
    }

    /**
     * Gets the value of the adressStudent property.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getAdressStudent() {
        return adressStudent;
    }

    /**
     * Sets the value of the adressStudent property.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setAdressStudent(String value) {
        this.adressStudent = value;
    }

    /**
     * Gets the value of the telStudent property.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getTelStudent() {
        return telStudent;
    }

    /**
     * Sets the value of the telStudent property.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setTelStudent(String value) {
        this.telStudent = value;
    }

    /**
     * Gets the value of the matieres property.
     * 
     * <p>
     * This accessor method returns a reference to the live list,
     * not a snapshot. Therefore any modification you make to the
     * returned list will be present inside the JAXB object.
     * This is why there is not a <CODE>set</CODE> method for the matieres property.
     * 
     * <p>
     * For example, to add a new item, do as follows:
     * <pre>
     *    getMatieres().add(newItem);
     * </pre>
     * 
     * 
     * <p>
     * Objects of the following type(s) are allowed in the list
     * {@link Matiere }
     * 
     * 
     */
    public List<Matiere> getMatieres() {
        if (matieres == null) {
            matieres = new ArrayList<Matiere>();
        }
        return this.matieres;
    }

}
