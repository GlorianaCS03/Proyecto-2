<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="ClassPackage.Usuario"%>
<%@page import="java.sql.*"%>
<%@page import="java.time.LocalTime"%>
<%@page import="java.time.format.DateTimeFormatter"%>

<%
    //Validar sesión y rol
    Usuario u = (Usuario) session.getAttribute("usuario");
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (u == null || idUsuario == null || rol == null || !"medico".equalsIgnoreCase(rol)) {
        response.sendRedirect("login.jsp");
        return;
    }

    //Datos del form
    String fecha = request.getParameter("fecha");
    String horaInicio = request.getParameter("horaInicio");
    String horaFin = request.getParameter("horaFin");

    if (fecha == null || fecha.isBlank()
            || horaInicio == null || horaInicio.isBlank()
            || horaFin == null || horaFin.isBlank()) {

        request.setAttribute("modalError", "Debes completar fecha, hora de inicio y hora de fin.");
        RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
        rd.forward(request, response);
        return;
    }

    //Validar que horaInicio < horaFin
    DateTimeFormatter f = DateTimeFormatter.ofPattern("HH:mm");
    try {
        LocalTime hi = LocalTime.parse(horaInicio, f);
        LocalTime hf = LocalTime.parse(horaFin, f);

        if (!hi.isBefore(hf)) {
            request.setAttribute("modalError", "La hora de inicio debe ser menor que la hora de fin.");
            RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
            rd.forward(request, response);
            return;
        }
    } catch (Exception e) {
        request.setAttribute("modalError", "Formato de hora inválido. Usa HH:mm.");
        RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
        rd.forward(request, response);
        return;
    }

    //Guardar horario en la BD
    DatabaseHelper db = new DatabaseHelper();
    try {
        db.insertHorario(idUsuario, fecha, horaInicio + ":00", horaFin + ":00");

        request.setAttribute("mensaje", "Horario guardado correctamente.");
    } catch (Exception ex) {
        request.setAttribute("modalError", "Error al guardar el horario: " + ex.getMessage());
    }

    //Volver al panel del médico
    RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
    rd.forward(request, response);
%>
