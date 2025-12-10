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
    if (idCitaStr == null || idCitaStr.isBlank()) {
        response.sendRedirect("pageMedico.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
    <head>
        <meta charset="UTF-8">
        <title>Reprogramar cita</title>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    </head>
    <body class="bg-body-tertiary d-flex justify-content-center align-items-center min-vh-100">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-md-5">
                    <div class="card border-0 shadow-sm">
                        <div class="card-body p-4">
                            <h5 class="card-title mb-3">Reprogramar cita</h5>
                            <p class="text-muted small mb-3">
                                Selecciona la nueva fecha y hora para esta cita.
                            </p>
                            <form action="reprogramarCitaValidate.jsp" method="post">
                                <input type="hidden" name="id_cita" value="<%= idCitaStr %>">

                                <div class="mb-3">
                                    <label for="fecha" class="form-label">Nueva fecha</label>
                                    <input type="date" class="form-control" id="fecha" name="fecha" required>
                                </div>

                                <div class="mb-3">
                                    <label for="hora" class="form-label">Nueva hora</label>
                                    <input type="time" class="form-control" id="hora" name="hora" required>
                                </div>

                                <div class="d-flex justify-content-between">
                                    <a href="pageMedico.jsp" class="btn btn-outline-secondary">Cancelar</a>
                                    <button type="submit" class="btn btn-primary">Guardar cambios</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </body>
</html>
