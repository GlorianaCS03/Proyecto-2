package ClassPackage;

public class Usuario {

    //Atributos
    private String nombre;
    private String correo;
    private String password;
    private String rol;         
    private String especialidad; 
    private String telefono;
    private String direccion;

    //Constructor general 
    public Usuario(String nombre, String correo, String password, String rol,
            String especialidad, String telefono, String direccion) {
        this.nombre = nombre;
        this.correo = correo;
        this.password = password;
        //Si no se envía rol o viene vacío, se asigna "paciente"
        this.rol = (rol == null || rol.isBlank()) ? "paciente" : rol;
        //Si es paciente, especialidad queda en null
        this.especialidad = especialidad;
        this.telefono = telefono;
        this.direccion = direccion;
    }

    //Constructor para pacientes
    public Usuario(String nombre, String correo, String password, String telefono, String direccion) {
        this(nombre, correo, password, "paciente", null, telefono, direccion);
    }

    //Constructor para médicos
    public Usuario(String nombre, String correo, String password, String especialidad,
            String telefono, String direccion) {
        this(nombre, correo, password, "medico", especialidad, telefono, direccion);
    }

    //Getters y Setters
    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getCorreo() {
        return correo;
    }

    public void setCorreo(String correo) {
        this.correo = correo;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRol() {
        return rol;
    }

    public void setRol(String rol) {
        this.rol = rol;
    }

    public String getEspecialidad() {
        return especialidad;
    }

    public void setEspecialidad(String especialidad) {
        this.especialidad = especialidad;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public String getDireccion() {
        return direccion;
    }

    public void setDireccion(String direccion) {
        this.direccion = direccion;
    }
}
