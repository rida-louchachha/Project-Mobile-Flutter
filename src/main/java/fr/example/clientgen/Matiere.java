
package fr.example.clientgen;

import javax.xml.bind.annotation.XmlAccessType;
import javax.xml.bind.annotation.XmlAccessorType;
import javax.xml.bind.annotation.XmlElement;
import javax.xml.bind.annotation.XmlType;


/**
 * <p>Java class for matiere complex type.
 * 
 * <p>The following schema fragment specifies the expected content contained within this class.
 * 
 * <pre>
 * &lt;complexType name="matiere"&gt;
 *   &lt;complexContent&gt;
 *     &lt;restriction base="{http://www.w3.org/2001/XMLSchema}anyType"&gt;
 *       &lt;sequence&gt;
 *         &lt;element name="codeMatiere" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/&gt;
 *         &lt;element name="desgMatiere" type="{http://www.w3.org/2001/XMLSchema}string" minOccurs="0"/&gt;
 *         &lt;element name="VHMatiere" type="{http://www.w3.org/2001/XMLSchema}double"/&gt;
 *       &lt;/sequence&gt;
 *     &lt;/restriction&gt;
 *   &lt;/complexContent&gt;
 * &lt;/complexType&gt;
 * </pre>
 * 
 * 
 */
@XmlAccessorType(XmlAccessType.FIELD)
@XmlType(name = "matiere", propOrder = {
    "codeMatiere",
    "desgMatiere",
    "vhMatiere"
})
public class Matiere {

    protected String codeMatiere;
    protected String desgMatiere;
    @XmlElement(name = "VHMatiere")
    protected double vhMatiere;

    /**
     * Gets the value of the codeMatiere property.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getCodeMatiere() {
        return codeMatiere;
    }

    /**
     * Sets the value of the codeMatiere property.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setCodeMatiere(String value) {
        this.codeMatiere = value;
    }

    /**
     * Gets the value of the desgMatiere property.
     * 
     * @return
     *     possible object is
     *     {@link String }
     *     
     */
    public String getDesgMatiere() {
        return desgMatiere;
    }

    /**
     * Sets the value of the desgMatiere property.
     * 
     * @param value
     *     allowed object is
     *     {@link String }
     *     
     */
    public void setDesgMatiere(String value) {
        this.desgMatiere = value;
    }

    /**
     * Gets the value of the vhMatiere property.
     * 
     */
    public double getVHMatiere() {
        return vhMatiere;
    }

    /**
     * Sets the value of the vhMatiere property.
     * 
     */
    public void setVHMatiere(double value) {
        this.vhMatiere = value;
    }

}
