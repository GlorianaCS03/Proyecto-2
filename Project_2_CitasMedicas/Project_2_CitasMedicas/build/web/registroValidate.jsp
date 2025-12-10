<%@page import="dbHelper.DatabaseHelper"%>
<%@ page import="java.sql.*, ClassPackage.Usuario" %>

<%
    String txtName = request.getParameter("txtName");
    String txtEmail = request.getParameter("txtEmail");
    String txtPassword = request.getParameter("txtPassword");
    String txtRol = request.getParameter("txtRol");
    String txtEspecialidad = request.getParameter("txtEspecialidad");
    String txtCodigoEspecialidad = request.getParameter("txtCodigoEspecialidad");
    String txtTelefono = request.getParameter("txtTelefono");
    String txtDireccion = request.getParameter("txtDireccion");

    if (txtRol == null || txtRol.isBlank()) {
        txtRol = "paciente";
    }

    //Validar campos básicos
    if (txtName == null || txtName.isBlank()
            || txtEmail == null || txtEmail.isBlank()
            || txtPassword == null || txtPassword.isBlank()
            || txtTelefono == null || txtTelefono.isBlank()
            || txtDireccion == null || txtDireccion.isBlank()) {

        request.setAttribute("modalError", "Debes completar nombre, correo, contraseña, teléfono y dirección.");
        RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
        rd.forward(request, response);
        return;
    }

    DatabaseHelper db = new DatabaseHelper();

    //Validar que el correo no exista
    boolean existe = db.correoExiste(txtEmail);
    if (existe) {
        request.setAttribute("modalError", "El correo ya está registrado");
        RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
        rd.forward(request, response);
        return;
    }

    //Lógica específica si el rol es MÉDICO
    if ("medico".equalsIgnoreCase(txtRol)) {
        if (txtEspecialidad == null || txtEspecialidad.isBlank()
                || txtCodigoEspecialidad == null || txtCodigoEspecialidad.isBlank()) {

            request.setAttribute("modalError", "Para registrarte como médico debes seleccionar una especialidad y escribir el código de acceso.");
            RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
            rd.forward(request, response);
            return;
        }

        //Validar código correcto para esa especialidad
        boolean codigoOk = db.validarCodigoEspecialidad(txtEspecialidad, txtCodigoEspecialidad);
        if (!codigoOk) {
            request.setAttribute("modalError", "Código de especialidad inválido.");
            RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
            rd.forward(request, response);
            return;
        }

        //Validar que no exista ya un médico con esa especialidad
        boolean yaHay = db.existeMedicoConEspecialidad(txtEspecialidad);
        if (yaHay) {
            request.setAttribute("modalError", "Ya existe un médico registrado con esa especialidad.");
            RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
            rd.forward(request, response);
            return;
        }

    } else {
        //paciente: especialidad null
        txtEspecialidad = null;
    }

    //Validar contraseña segura
    boolean passwordSegura = true;

    if (txtPassword == null || txtPassword.isBlank()) {
        passwordSegura = false;
    } else {
        passwordSegura = txtPassword.length() >= 8
                && txtPassword.matches(".*[A-Z].*") 
                && txtPassword.matches(".*[a-z].*") 
                && txtPassword.matches(".*\\d.*");    
    }

    if (!passwordSegura) {
        request.setAttribute("modalError",
                "La contraseña debe tener mínimo 8 caracteres, una mayúscula, una minúscula y un número.");
        RequestDispatcher rd = request.getRequestDispatcher("/registro.jsp");
        rd.forward(request, response);
        return;
    }

    Usuario nuevo;
    if ("medico".equalsIgnoreCase(txtRol)) {
        //Constructor de médico: (nombre, correo, password, especialidad, telefono, direccion)
        nuevo = new Usuario(txtName, txtEmail, txtPassword, txtEspecialidad, txtTelefono, txtDireccion);
    } else {
        //Constructor de paciente: (nombre, correo, password, telefono, direccion)
        nuevo = new Usuario(txtName, txtEmail, txtPassword, txtTelefono, txtDireccion);
    }

    db.insertUsuario(nuevo);

    RequestDispatcher rd = request.getRequestDispatcher("/login.jsp");
    rd.forward(request, response);
%>
