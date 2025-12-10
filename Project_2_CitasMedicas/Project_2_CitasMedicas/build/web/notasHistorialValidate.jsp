<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="ClassPackage.Usuario"%>

<%
    Usuario u = (Usuario) session.getAttribute("usuario");
    Integer idMedico = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (u == null || idMedico == null || rol == null || !"medico".equalsIgnoreCase(rol)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String idCitaStr = request.getParameter("id_cita");
    String idPacienteStr = request.getParameter("id_paciente");
    String notas = request.getParameter("notas");

    if (idCitaStr == null || idCitaStr.isBlank()
            || idPacienteStr == null || idPacienteStr.isBlank()
            || notas == null || notas.isBlank()) {

        request.setAttribute("modalError", "Debes indicar cita, paciente y las notas médicas.");
        RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
        rd.forward(request, response);
        return;
    }

    int idCita = Integer.parseInt(idCitaStr);
    int idPaciente = Integer.parseInt(idPacienteStr);

    DatabaseHelper db = new DatabaseHelper();

    db.insertHistorial(idCita, idPaciente, idMedico, notas);

    request.setAttribute("mensaje", "Notas guardadas correctamente en el historial.");

    RequestDispatcher rd = request.getRequestDispatcher("/pageMedico.jsp");
    rd.forward(request, response);
%>
