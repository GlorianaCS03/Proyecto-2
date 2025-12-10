<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="ClassPackage.Usuario"%>

<%
    Usuario u = (Usuario) session.getAttribute("usuario");
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (u == null || idUsuario == null || rol == null || !"medico".equalsIgnoreCase(rol)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String idCitaStr = request.getParameter("id_cita");
    String fecha     = request.getParameter("fecha");
    String hora      = request.getParameter("hora");

    if (idCitaStr == null || idCitaStr.isBlank()
            || fecha == null || fecha.isBlank()
            || hora == null || hora.isBlank()) {

        request.setAttribute("modalError", "Datos inválidos para reprogramar la cita.");
        RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
        rd.forward(request, response);
        return;
    }

    int idCita = Integer.parseInt(idCitaStr);

    DatabaseHelper db = new DatabaseHelper();
    db.reprogramarCita(idCita, fecha, hora);

    request.setAttribute("mensaje", "Cita reprogramada correctamente.");

    //Registrar notificación para el médico que reprograma
    java.sql.Timestamp ahora = new java.sql.Timestamp(System.currentTimeMillis());
    String textoAccion = "Cita reprogramada para " + fecha + " a las " + hora + " (id_cita=" + idCita + ")";
    db.insertNotificacion(
            idUsuario,
            idCita,
            textoAccion,
            ahora
    );

    RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
    rd.forward(request, response);
%>

