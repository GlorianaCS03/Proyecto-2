<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="java.sql.*"%>
<%@page import="ClassPackage.Usuario"%>
<%@page import="java.time.LocalTime"%>
<%@page import="java.time.format.DateTimeFormatter"%>

<%
    //Validar sesión y rol
    Usuario u = (Usuario) session.getAttribute("usuario");
    Integer idPaciente = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (u == null || idPaciente == null || rol == null || !"paciente".equalsIgnoreCase(rol)) {
        response.sendRedirect("login.jsp");
        return;
    }

    //Datos del form
    String especialidad = request.getParameter("especialidad");
    String fecha = request.getParameter("fecha");  
    String hora = request.getParameter("hora");   

    if (especialidad == null || especialidad.isBlank()
            || fecha == null || fecha.isBlank()
            || hora == null || hora.isBlank()) {

        request.setAttribute("modalError", "Debes completar todos los campos de la cita.");
        RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
        rd.forward(request, response);
        return;
    }

    DatabaseHelper db = new DatabaseHelper();

    //Buscar un médico con esa especialidad
    int idMedico = -1;
    ResultSet rsMedicos = null;
    try {
        rsMedicos = db.getMedicosPorEspecialidad(especialidad);
        if (rsMedicos != null && rsMedicos.next()) {
            idMedico = rsMedicos.getInt("id_usuario");
        } else {
            request.setAttribute("modalError", "No hay médicos registrados para esa especialidad.");
            RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
            rd.forward(request, response);
            return;
        }
    } catch (Exception ex) {
        request.setAttribute("modalError", "Error al buscar médicos: " + ex.getMessage());
        RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
        rd.forward(request, response);
        return;
    } finally {
        if (rsMedicos != null) try { rsMedicos.close(); } catch (SQLException e) {}
    }

    //Validar formato de hora y comprobar que está dentro de un horario del médico
    fecha = fecha.trim();
    hora = hora.trim();

    DateTimeFormatter fHHmm = DateTimeFormatter.ofPattern("HH:mm");
    DateTimeFormatter fHHmmss = DateTimeFormatter.ofPattern("HH:mm:ss");
    LocalTime horaSeleccionada = null;

    try {
        if (hora.length() == 5) { 
            horaSeleccionada = LocalTime.parse(hora, fHHmm);
        } else if (hora.length() == 8) { // 
            horaSeleccionada = LocalTime.parse(hora, fHHmmss);
        } else {
            try {
                horaSeleccionada = LocalTime.parse(hora, fHHmm);
            } catch (Exception e1) {
                horaSeleccionada = LocalTime.parse(hora, fHHmmss);
            }
        }
    } catch (Exception e) {
        request.setAttribute("modalError", "Formato de hora inválido. Usa HH:mm (ej: 11:30).");
        RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
        rd.forward(request, response);
        return;
    }

    boolean dentroHorario = false;
    ResultSet rsHor = null;
    try {
        rsHor = db.getHorariosMedicoEnFecha(idMedico, fecha);
        boolean huboAlguno = false;

        while (rsHor != null && rsHor.next()) {
            huboAlguno = true;
            String hi = rsHor.getString("hora_inicio");
            String hf = rsHor.getString("hora_fin");
            if (hi == null || hf == null) continue;

            hi = hi.trim();
            hf = hf.trim();

            LocalTime inicio = null;
            LocalTime fin = null;

            try {
                inicio = (hi.length() == 5) ? LocalTime.parse(hi, fHHmm) : LocalTime.parse(hi, fHHmmss);
            } catch (Exception ex1) {
                try { inicio = LocalTime.parse(hi, fHHmm); } catch (Exception e2) { continue; }
            }
            try {
                fin = (hf.length() == 5) ? LocalTime.parse(hf, fHHmm) : LocalTime.parse(hf, fHHmmss);
            } catch (Exception ex2) {
                try { fin = LocalTime.parse(hf, fHHmm); } catch (Exception e3) { continue; }
            }

            if (!horaSeleccionada.isBefore(inicio) && horaSeleccionada.isBefore(fin)) {
                dentroHorario = true;
                break;
            }
        }

        if (!huboAlguno) {
            request.setAttribute("modalError", "El médico no tiene horarios definidos para esa fecha.");
            RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
            rd.forward(request, response);
            return;
        }
    } catch (Exception ex) {
        request.setAttribute("modalError", "Error al verificar horarios del médico: " + ex.getMessage());
        RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
        rd.forward(request, response);
        return;
    } finally {
        if (rsHor != null) try { rsHor.close(); } catch (SQLException e) {}
    }

    if (!dentroHorario) {
        request.setAttribute("modalError", "El horario seleccionado no está dentro de los bloques disponibles del médico para esa fecha.");
        RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
        rd.forward(request, response);
        return;
    }

    //Crear la cita 
    boolean creada = false;
    try {
        creada = db.crearCitaSiDisponible(idPaciente, idMedico, fecha, hora, "pendiente");
    } catch (Exception ex) {
        request.setAttribute("modalError", "Error al crear la cita: " + ex.getMessage());
        RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
        rd.forward(request, response);
        return;
    }

    if (!creada) {
        request.setAttribute("modalError", "Ese horario ya está ocupado para ese médico.");
    } else {
        request.setAttribute("mensaje", "Cita creada correctamente.");

        java.sql.Timestamp ahora = new java.sql.Timestamp(System.currentTimeMillis());

        db.insertNotificacion(idPaciente, null, "Cita creada para " + fecha + " a las " + hora, ahora);
        db.insertNotificacion(idMedico, null, "Nuevo paciente con cita para " + fecha + " a las " + hora, ahora);
    }

    RequestDispatcher rd = request.getRequestDispatcher("/pagePaciente.jsp");
    rd.forward(request, response);
%>
