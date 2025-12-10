<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="java.sql.*"%>
<%@page import="ClassPackage.Usuario"%>

<%
    Usuario u = (Usuario) session.getAttribute("usuario");
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (u == null || idUsuario == null || rol == null || !"medico".equalsIgnoreCase(rol)) {
        response.sendRedirect("login.jsp");
        return;
    }

    DatabaseHelper db = new DatabaseHelper();
    ResultSet rsCitas     = db.getCitasDeMedico(idUsuario);
    ResultSet rsHistorial = db.getHistorialDeMedico(idUsuario);
    ResultSet rsHorarios  = db.getHorariosDeMedico(idUsuario); 

    String mensaje = (String) request.getAttribute("mensaje");
    String error   = (String) request.getAttribute("modalError");
%>

<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
    <head>
        <meta charset="UTF-8">
        <title>Panel Médico</title>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />
    </head>
    <body class="bg-body-tertiary">
        <!-- Navbar -->
        <nav class="navbar navbar-expand-lg bg-white shadow-sm mb-4">
            <div class="container">
                <a class="navbar-brand fw-semibold" href="#">
                    <i class="bi bi-hospital me-2"></i>Sistema de Citas Médicas
                </a>
                <div class="ms-auto d-flex align-items-center">
                    <span class="me-3 small text-muted">
                        Médico: <strong><%= u.getNombre() %></strong>
                        <% if (u.getEspecialidad() != null) { %>
                            | <span class="text-secondary"><%= u.getEspecialidad() %></span>
                        <% } %>
                    </span>
                    <a href="logout.jsp" class="btn btn-outline-secondary btn-sm">
                        <i class="bi bi-box-arrow-right me-1"></i>Salir
                    </a>
                </div>
            </div>
        </nav>

        <div class="container pb-5">

            <% if (mensaje != null) { %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <%= mensaje %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <% if (error != null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <%= error %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <div class="row g-4">
                <!-- Definir horario + lista de horarios -->
                <div class="col-lg-4">
                    <div class="card border-0 shadow-sm mb-4">
                        <div class="card-body">
                            <h5 class="card-title mb-3">
                                <i class="bi bi-clock-history me-2"></i>Definir horario de atención
                            </h5>

                            <form action="definirHorarioValidate.jsp" method="post">
                                <div class="mb-3">
                                    <label for="fechaHorario" class="form-label">Fecha</label>
                                    <input type="date" class="form-control" id="fechaHorario" name="fecha" required>
                                </div>
                                <div class="mb-3">
                                    <label for="horaInicio" class="form-label">Hora inicio</label>
                                    <input type="time" class="form-control" id="horaInicio" name="horaInicio" required>
                                </div>
                                <div class="mb-3">
                                    <label for="horaFin" class="form-label">Hora fin</label>
                                    <input type="time" class="form-control" id="horaFin" name="horaFin" required>
                                </div>
                                <div class="d-grid">
                                    <button type="submit" class="btn btn-primary">
                                        <i class="bi bi-plus-circle me-1"></i>Guardar horario
                                    </button>
                                </div>
                            </form>

                            <hr class="my-4">

                            <h6 class="mb-2">
                                <i class="bi bi-list-ul me-1"></i>Horarios definidos
                            </h6>

                            <div class="table-responsive">
                                <table class="table table-sm table-hover align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Fecha</th>
                                            <th>Inicio</th>
                                            <th>Fin</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            boolean tieneHorarios = false;
                                            while (rsHorarios != null && rsHorarios.next()) {
                                                tieneHorarios = true;
                                        %>
                                            <tr>
                                                <td><%= rsHorarios.getString("fecha") %></td>
                                                <td><%= rsHorarios.getString("hora_inicio") %></td>
                                                <td><%= rsHorarios.getString("hora_fin") %></td>
                                            </tr>
                                        <%
                                            }
                                            if (!tieneHorarios) {
                                        %>
                                            <tr>
                                                <td colspan="3" class="text-muted small">
                                                    Aún no has definido horarios de atención.
                                                </td>
                                            </tr>
                                        <%
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>

                        </div>
                    </div>
                </div>

                <!-- Citas solicitadas -->
                <div class="col-lg-8">
                    <div class="card border-0 shadow-sm">
                        <div class="card-body">
                            <h5 class="card-title mb-3">
                                <i class="bi bi-calendar-day me-2"></i>Citas solicitadas
                            </h5>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Paciente</th>
                                            <th>Fecha</th>
                                            <th>Hora</th>
                                            <th>Estado</th>
                                            <th class="text-end">Acciones</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            boolean tieneCitas = false;
                                            while (rsCitas != null && rsCitas.next()) {
                                                tieneCitas = true;
                                                int idCita = rsCitas.getInt("id_cita");
                                        %>
                                            <tr>
                                                <td><%= rsCitas.getString("nombre_paciente") %></td>
                                                <td><%= rsCitas.getString("fecha") %></td>
                                                <td><%= rsCitas.getString("hora") %></td>
                                                <td><%= rsCitas.getString("estado") %></td>
                                                <td class="text-end">
                                                    <!-- Aceptar -->
                                                    <form action="gestionarCitaValidate.jsp" method="post" class="d-inline">
                                                        <input type="hidden" name="id_cita" value="<%= idCita %>">
                                                        <input type="hidden" name="accion" value="aceptar">
                                                        <button type="submit" class="btn btn-sm btn-success">
                                                            <i class="bi bi-check-lg"></i>
                                                        </button>
                                                    </form>

                                                    <!-- Rechazar -->
                                                    <form action="gestionarCitaValidate.jsp" method="post" class="d-inline">
                                                        <input type="hidden" name="id_cita" value="<%= idCita %>">
                                                        <input type="hidden" name="accion" value="rechazar">
                                                        <button type="submit" class="btn btn-sm btn-outline-danger">
                                                            <i class="bi bi-x-lg"></i>
                                                        </button>
                                                    </form>

                                                    <!-- Reprogramar -->
                                                    <form action="reprogramarCita.jsp" method="get" class="d-inline">
                                                        <input type="hidden" name="id_cita" value="<%= idCita %>">
                                                        <button type="submit" class="btn btn-sm btn-outline-secondary">
                                                            <i class="bi bi-arrow-repeat"></i>
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        <%
                                            }
                                            if (!tieneCitas) {
                                        %>
                                            <tr>
                                                <td colspan="5" class="text-muted small">
                                                    No tienes citas registradas.
                                                </td>
                                            </tr>
                                        <%
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div> 
            </div> 

            <!-- Historial de pacientes atendidos -->
            <div class="row g-4 mt-3">
                <div class="col-12">
                    <div class="card border-0 shadow-sm">
                        <div class="card-body">
                            <h5 class="card-title mb-3">
                                <i class="bi bi-journal-medical me-2"></i>Historial de pacientes atendidos
                            </h5>

                            <div class="table-responsive">
                                <table class="table table-hover align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Paciente</th>
                                            <th>Fecha</th>
                                            <th>Hora</th>
                                            <th>Estado</th>
                                            <th>Notas actuales</th>
                                            <th class="text-end">Agregar / editar notas</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            boolean tieneHist = false;
                                            while (rsHistorial != null && rsHistorial.next()) {
                                                tieneHist = true;
                                        %>
                                            <tr>
                                                <td><%= rsHistorial.getString("nombre_paciente") %></td>
                                                <td><%= rsHistorial.getString("fecha") %></td>
                                                <td><%= rsHistorial.getString("hora") %></td>
                                                <td><%= rsHistorial.getString("estado") %></td>
                                                <td><%= rsHistorial.getString("notas") %></td>
                                                <td class="text-end">
                                                    <form action="notasHistorialValidate.jsp" method="post" class="d-flex gap-1">
                                                        <input type="hidden" name="id_cita" value="<%= rsHistorial.getInt("id_cita") %>">
                                                        <input type="hidden" name="id_paciente" value="<%= rsHistorial.getInt("id_paciente") %>">
                                                        <input type="text" name="notas" class="form-control form-control-sm" placeholder="Escribe diagnóstico o recomendaciones">
                                                        <button type="submit" class="btn btn-sm btn-primary">
                                                            <i class="bi bi-save"></i>
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        <%
                                            }
                                            if (!tieneHist) {
                                        %>
                                            <tr>
                                                <td colspan="6" class="text-muted small">
                                                    Aún no tienes historial registrado.
                                                </td>
                                            </tr>
                                        <%
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>

                        </div>
                    </div>
                </div>
            </div>

        </div> 
    </body>
</html>
