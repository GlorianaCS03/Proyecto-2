<%@page import="dbHelper.DatabaseHelper"%>
<%@page import= "java.sql.ResultSet"%>
<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
    <head>
        <title>Sign up - Project 2</title>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />
    </head>
    <body class="bg-body-tertiary d-flex justify-content-center align-items-center min-vh-100">
        <%
            DatabaseHelper db = new DatabaseHelper();
            ResultSet rsEsp = db.getEspecialidades();
        %>
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-md-6 col-lg-5">
                    <div class="card border-0 shadow rounded-4">
                        <div class="card-body p-4 p-md-5 text-center">

                            <!-- Icono -->
                            <div class="mb-3">
                                <span class="bg-primary bg-gradient rounded-circle d-inline-flex align-items-center justify-content-center p-3">
                                    <i class="bi bi-person-plus fs-2 text-white"></i>
                                </span>
                            </div>

                            <h3 class="fw-bold mb-2">Crear cuenta</h3>
                            <p class="text-muted mb-4">Regístrate para acceder a tu panel</p>

                            <!-- Empieza el form -->
                            <form action="registroValidate.jsp" method="post" class="text-start">
                                <!-- Nombre -->
                                <div class="form-floating mb-3">
                                    <input type="text" class="form-control" id="txtName" name="txtName" placeholder="Tu nombre" required>
                                    <label for="txtName">Nombre</label>
                                </div>

                                <!-- Correo -->
                                <div class="form-floating mb-3">
                                    <input type="email" class="form-control" id="txtEmail" name="txtEmail" placeholder="correo@dominio.com" required>
                                    <label for="txtEmail">Correo electrónico</label>
                                </div>

                                <!-- Contraseña -->
                                <div class="form-floating mb-3">
                                    <input type="password" class="form-control" id="txtPassword" name="txtPassword" placeholder="Contraseña" required>
                                    <label for="txtPassword">Contraseña</label>
                                </div>

                                <!-- Teléfono -->
                                <div class="form-floating mb-3">
                                    <input type="text" class="form-control" id="txtTelefono" name="txtTelefono"
                                           placeholder="Teléfono" required>
                                    <label for="txtTelefono">Teléfono</label>
                                </div>

                                <!-- Dirección -->
                                <div class="form-floating mb-3">
                                    <input type="text" class="form-control" id="txtDireccion" name="txtDireccion"
                                           placeholder="Dirección" required>
                                    <label for="txtDireccion">Dirección</label>
                                </div>


                                <!-- radio rol -->
                                <div class="mb-3 text-start">
                                    <label class="form-label d-block mb-2">Rol</label>
                                    <div class="form-check form-check-inline">
                                        <input class="form-check-input" type="radio" name="txtRol" id="rolPaciente" value="paciente" checked>
                                        <label class="form-check-label" for="rolPaciente">Paciente</label>
                                    </div>
                                    <div class="form-check form-check-inline">
                                        <input class="form-check-input" type="radio" name="txtRol" id="rolMedico" value="medico">
                                        <label class="form-check-label" for="rolMedico">Médico</label>
                                    </div>
                                </div>

                                <!-- Especialidad -->
                                <div class="mb-3" id="grupoEspecialidad" style="display:none;">
                                    <label for="txtEspecialidad" class="form-label">Especialidad</label>
                                    <select class="form-select" id="txtEspecialidad" name="txtEspecialidad">
                                        <option value="" selected disabled>Selecciona una especialidad</option>
                                        <% while (rsEsp != null && rsEsp.next()) {%>
                                        <option value="<%= rsEsp.getString("nombre")%>"><%= rsEsp.getString("nombre")%></option>
                                        <% } %>
                                    </select>
                                </div>

                                <!-- Código de especialidad -->
                                <div class="mb-3" id="grupoCodigoEspecialidad" style="display:none;">
                                    <label for="txtCodigoEspecialidad" class="form-label">Código de acceso de la especialidad</label>
                                    <input type="text" class="form-control" id="txtCodigoEspecialidad" name="txtCodigoEspecialidad" placeholder="Ingresa el código">
                                </div>

                                <button type="submit" class="btn btn-primary btn-lg w-100 rounded-pill">
                                    Registrarme
                                </button>
                            </form>

                            <div class="mt-4">
                                <span class="text-muted small">¿Ya tienes cuenta?</span>
                                <a href="login.jsp" class="small ms-1 text-decoration-none">Inicia sesión</a>
                            </div>
                        </div>
                    </div>

                    <div class="text-muted small mt-4 text-center">© 2025 GSJ System II</div>
                </div>
            </div>
        </div>

        <%
            String modalErr = (String) request.getAttribute("modalError");
        %>

        <!-- Modal Error -->
        <div class="modal fade" id="modalError" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content bg-body">
                    <div class="modal-header">
                        <h5 class="modal-title">Algo salió mal</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <%= (modalErr != null ? modalErr : "")%>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Modal Error de registro -->
        <div class="modal fade" id="modalErrorRegistro" tabindex="-1" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content bg-body">
                    <div class="modal-header">
                        <h5 class="modal-title">Error en el registro</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <%= (modalErr != null ? modalErr : "")%>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                    </div>
                </div>
            </div>
        </div>

        <script>
            document.addEventListener('DOMContentLoaded', function () {
                function toggleEspecialidad() {
                    const selected = document.querySelector('input[name="txtRol"]:checked').value;
                    const show = selected === 'medico';
                    document.getElementById('grupoEspecialidad').style.display = show ? 'block' : 'none';
                    document.getElementById('grupoCodigoEspecialidad').style.display = show ? 'block' : 'none';
                }
                document.querySelectorAll('input[name="txtRol"]').forEach(el => el.addEventListener('change', toggleEspecialidad));
                toggleEspecialidad();
            });
        </script>
        <script>
            document.addEventListener("DOMContentLoaded", function () {
            <% if (modalErr != null) { %>
                new bootstrap.Modal(document.getElementById('modalErrorRegistro')).show();
            <% }%>
            });
        </script>

    </body>
</html>




