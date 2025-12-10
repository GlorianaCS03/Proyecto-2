<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="java.sql.*, ClassPackage.Usuario"%>

<%
    //Capturamos los datos del form
    String txtEmail = request.getParameter("txtEmail");
    String txtPassword = request.getParameter("txtPassword");

    //Validación básica de espacvios vacíos
    if (txtEmail == null || txtEmail.isBlank() || txtPassword == null || txtPassword.isBlank()) {
        request.setAttribute("modalError", "Debes ingresar correo y contraseña");
        RequestDispatcher rd = request.getRequestDispatcher("/login.jsp");
        rd.forward(request, response);
        return;
    }

    DatabaseHelper db = new DatabaseHelper();
    ResultSet rs = null;

    try {
        rs = db.validarLogin(txtEmail, txtPassword);

        if (rs != null && rs.next()) {
            //Datos desde la BD
            int idUsuario = rs.getInt("id_usuario");
            String nombreDB = rs.getString("nombre");
            String correoDB = rs.getString("correo");
            String passwordDB = rs.getString("contraseña");
            String rolDB = rs.getString("rol");
            String especialidad = rs.getString("especialidad");
            String telefono = rs.getString("telefono");
            String direccion = rs.getString("direccion");

            //Creamos el objeto Usuario usando la nueva clase
            Usuario user = new Usuario(nombreDB,correoDB,passwordDB,rolDB,especialidad,telefono,direccion
            );

            //Guardamos en sesión
            session.setAttribute("usuario", user);
            session.setAttribute("idUsuario", idUsuario);
            session.setAttribute("rol", rolDB);

            //Elegimos a qué página mandar según el rol
            String destino;
            if ("medico".equalsIgnoreCase(rolDB)) {
                destino = "/pageMedico.jsp";    
            } else {
                destino = "/pagePaciente.jsp"; 
            }

            RequestDispatcher rd = request.getRequestDispatcher(destino);
            rd.forward(request, response);

        } else {
            //Credenciales inválidas
            request.setAttribute("modalError", "Correo o contraseña incorrectos");
            RequestDispatcher rd = request.getRequestDispatcher("/login.jsp");
            rd.forward(request, response);
        }
    } catch (SQLException ex) {
        throw new RuntimeException("Error al validar login", ex);
    } finally {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
            }
        }
    }
%>

