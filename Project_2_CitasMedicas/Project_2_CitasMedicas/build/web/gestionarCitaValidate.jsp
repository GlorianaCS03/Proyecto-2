<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="ClassPackage.Usuario"%>

<%
    Usuario u = (Usuario) session.getAttribute("usuario");
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (u == null || idUsuario == null || rol == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String idCitaStr = request.getParameter("id_cita");
    String accion = request.getParameter("accion");

    if (idCitaStr == null || idCitaStr.isBlank() || accion == null || accion.isBlank()) {
        request.setAttribute("modalError", "Acción inválida sobre la cita.");
        String destinoErr = "paciente".equalsIgnoreCase(rol) ? "/pagePaciente.jsp" : "/pageMedico.jsp";
        RequestDispatcher rd = request.getRequestDispatcher(destinoErr);
        rd.forward(request, response);
        return;
    }

    int idCita = Integer.parseInt(idCitaStr);

    DatabaseHelper db = new DatabaseHelper();

    String nuevoEstado = null;
    String mensaje = null;
    String textoAccion = null;

    if ("cancelar".equalsIgnoreCase(accion) && "paciente".equalsIgnoreCase(rol)) {
        nuevoEstado = "cancelada";
        mensaje = "La cita ha sido cancelada.";
        textoAccion = "Cita cancelada por el paciente (id_cita=" + idCita + ")";
    } else if ("aceptar".equalsIgnoreCase(accion) && "medico".equalsIgnoreCase(rol)) {
        nuevoEstado = "confirmada";
        mensaje = "La cita ha sido confirmada.";
        textoAccion = "Cita confirmada por el médico (id_cita=" + idCita + ")";
    } else if ("rechazar".equalsIgnoreCase(accion) && "medico".equalsIgnoreCase(rol)) {
        nuevoEstado = "rechazada";
        mensaje = "La cita ha sido rechazada.";
        textoAccion = "Cita rechazada por el médico (id_cita=" + idCita + ")";
    }

    if (nuevoEstado == null) {
        request.setAttribute("modalError", "No tienes permisos para realizar esta acción.");
    } else {
        db.updateEstadoCita(idCita, nuevoEstado);
        request.setAttribute("mensaje", mensaje);

        //Registrar notificación para el usuario que realiza la acción
        java.sql.Timestamp ahora = new java.sql.Timestamp(System.currentTimeMillis());
        db.insertNotificacion(
                idUsuario,
                idCita,
                textoAccion,
                ahora
        );
    }

    String destino = "paciente".equalsIgnoreCase(rol) ? "/pagePaciente.jsp" : "/pageMedico.jsp";
    RequestDispatcher rd = request.getRequestDispatcher(destino);
    rd.forward(request, response);
%>
