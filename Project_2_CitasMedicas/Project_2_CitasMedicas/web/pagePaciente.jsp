<%@page import="dbHelper.DatabaseHelper"%>
<%@page import="java.sql.*"%>
<%@page import="ClassPackage.Usuario"%>

<%
    Usuario u = (Usuario) session.getAttribute("usuario");
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    String rol = (String) session.getAttribute("rol");

    if (u == null || idUsuario == null || rol == null || !"paciente".equalsIgnoreCase(rol)) {
        response.sendRedirect("login.jsp");
        return;
    }

    DatabaseHelper db = new DatabaseHelper();
    ResultSet rsCitas = db.getCitasDePaciente(idUsuario);
    ResultSet rsNotificaciones = db.getNotificacionesDeUsuario(idUsuario);
    ResultSet rsHistorial = db.getHistorialDePaciente(idUsuario);

    String mensaje = (String) request.getAttribute("mensaje");
    String error = (String) request.getAttribute("modalError");

%>

<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
    <head>
        <meta charset="UTF-8">
        <title>Panel Paciente</title>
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
                        Paciente: <strong><%= u.getNombre()%></strong>
                    </span>
                    <a href="logout.jsp" class="btn btn-outline-secondary btn-sm">
                        <i class="bi bi-box-arrow-right me-1"></i>Salir
                    </a>
                </div>
            </div>
        </nav>

        <div class="container pb-5">

            <% if (mensaje != null) {%>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <%= mensaje%>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% } %>

            <% if (error != null) {%>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <%= error%>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% } %>

            <div class="row g-4">
                <!-- Agendar cita -->
                <div class="col-lg-4">
                    <div class="card border-0 shadow-sm">
                        <div class="card-body">
                            <h5 class="card-title mb-3">
                                <i class="bi bi-calendar-plus me-2"></i>Agendar nueva cita
                            </h5>

                            <form action="agendarCitaValidate.jsp" method="post">
                                <div class="mb-3">
                                    <label for="especialidad" class="form-label">Especialidad</label>
                                    <select class="form-select" id="especialidad" name="especialidad" required>
                                        <option value="" selected disabled>Selecciona una especialidad</option>
                                        <option value="Medicina General">Medicina General</option>
                                        <option value="Odontología">Odontología</option>
                                        <option value="Dermatología">Dermatología</option>
                                        <option value="Pediatría">Pediatría</option>
                                        <option value="Ginecología">Ginecología</option>
                                    </select>
                                </div>

                                <div class="mb-3">
                                    <label for="fecha" class="form-label">Fecha</label>
                                    <input type="date" class="form-control" id="fecha" name="fecha" required>
                                </div>

                                <div class="mb-3">
                                    <label for="hora" class="form-label">Hora</label>
                                    <input type="time" class="form-control" id="hora" name="hora" required>
                                </div>

                                <div class="d-grid">
                                    <button type="submit" class="btn btn-primary">
                                        <i class="bi bi-check-circle me-1"></i>Confirmar cita
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- Mis citas -->
                <div class="col-lg-8">
                    <div class="card border-0 shadow-sm">
                        <div class="card-body">
                            <h5 class="card-title mb-3">
                                <i class="bi bi-calendar-check me-2"></i>Mis citas
                            </h5>

                            <div class="table-responsive">
                                <table class="table table-hover align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Médico</th>
                                            <th>Especialidad</th>
                                            <th>Fecha</th>
                                            <th>Hora</th>
                                            <th>Estado</th>
                                            <th class="text-end">Acción</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            boolean tieneCitas = false;
                                            while (rsCitas != null && rsCitas.next()) {
                                                tieneCitas = true;
                                        %>
                                        <tr>
                                            <td><%= rsCitas.getString("nombre_medico")%></td>
                                            <td><%= rsCitas.getString("especialidad")%></td>
                                            <td><%= rsCitas.getString("fecha")%></td>
                                            <td><%= rsCitas.getString("hora")%></td>
                                            <td><%= rsCitas.getString("estado")%></td>
                                            <td class="text-end">
                                                <% if (!"cancelada".equalsIgnoreCase(rsCitas.getString("estado"))) {%>
                                                <form action="gestionarCitaValidate.jsp" method="post" class="d-inline">
                                                    <input type="hidden" name="id_cita" value="<%= rsCitas.getInt("id_cita")%>">
                                                    <input type="hidden" name="accion" value="cancelar">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger">
                                                        <i class="bi bi-x-circle"></i>
                                                    </button>
                                                </form>
                                                <% } %>
                                            </td>
                                        </tr>
                                        <%
                                            }
                                            if (!tieneCitas) {
                                        %>
                                        <tr>
                                            <td colspan="6" class="text-muted small">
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

            <!-- Mis notificaciones -->
            <div class="row g-4 mt-3">
                <div class="col-lg-6 col-xl-5">
                    <div class="card border-0 shadow-sm">
                        <div class="card-body">
                            <h5 class="card-title mb-3">
                                <i class="bi bi-bell me-2"></i>Mis notificaciones
                            </h5>

                            <div class="table-responsive">
                                <table class="table table-sm align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Acción</th>
                                            <th>Fecha y hora</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            boolean tieneNotif = false;
                                            while (rsNotificaciones != null && rsNotificaciones.next()) {
                                                tieneNotif = true;
                                        %>
                                        <tr>
                                            <td><%= rsNotificaciones.getString("accion")%></td>
                                            <td><%= rsNotificaciones.getString("fecha_hora")%></td>
                                        </tr>
                                        <%
                                            }
                                            if (!tieneNotif) {
                                        %>
                                        <tr>
                                            <td colspan="2" class="text-muted small">
                                                No tienes notificaciones registradas.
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
            <!-- Historial de consultas -->
            <div class="row g-4 mt-3">
                <div class="col-12">
                    <div class="card border-0 shadow-sm">
                        <div class="card-body">
                            <h5 class="card-title mb-3">
                                <i class="bi bi-journal-medical me-2"></i>Historial de consultas
                            </h5>

                            <div class="table-responsive">
                                <table class="table table-hover align-middle">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Médico</th>
                                            <th>Especialidad</th>
                                            <th>Notas médicas</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <%
                                            boolean tieneHistPac = false;
                                            while (rsHistorial != null && rsHistorial.next()) {
                                                tieneHistPac = true;
                                        %>
                                        <tr>
                                            <td><%= rsHistorial.getString("nombre_medico")%></td>
                                            <td><%= rsHistorial.getString("especialidad")%></td>
                                            <td><%= rsHistorial.getString("notas")%></td>
                                        </tr>
                                        <%
                                            }
                                            if (!tieneHistPac) {
                                        %>
                                        <tr>
                                            <td colspan="3" class="text-muted small">
                                                Aún no tienes historial de consultas registrado.
                                            </td>
                                        </tr>
                                        <%
                                            }
                                        %>
                                    </tbody>
                                </table>
                            </div>

                            </d


                        </div>
                        </body>
                        </html>
