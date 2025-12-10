<!DOCTYPE html>
<html lang="es" data-bs-theme="light">
    <head>
        <title>Iniciar sesión - Project 2</title>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"/>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet" />
    </head>

    <body class="bg-body-tertiary d-flex justify-content-center align-items-center min-vh-100">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-md-6 col-lg-5">

                    <div class="card bg-body border-0 shadow rounded-4">
                        <div class="card-body p-4 p-md-5 text-center">

                            <!-- Icono -->
                            <div class="mb-3">
                                <span class="bg-primary bg-gradient rounded-circle d-inline-flex align-items-center justify-content-center p-3">
                                    <i class="bi bi-shield-lock fs-2 text-white"></i>
                                </span>
                            </div>

                            <h3 class="fw-bold mb-2">Inicia sesión</h3>
                            <p class="text-muted mb-4">Accede a tu panel personal</p>

                            <!-- Empieza el Form -->
                            <form action="LoginValidate.jsp" method="post" class="text-start">
                                <div class="form-floating mb-3">
                                    <input type="email" class="form-control" id="txtEmail" name="txtEmail" placeholder="correo@dominio.com" required>
                                    <label for="txtEmail">Correo electrónico</label>
                                </div>

                                <div class="form-floating mb-3">
                                    <input type="password" class="form-control" id="txtPassword" name="txtPassword" placeholder="Contraseña" required>
                                    <label for="txtPassword">Contraseña</label>
                                </div>

                                <button type="submit" class="btn btn-primary btn-lg w-100 rounded-pill">Entrar</button>
                            </form>

                            <div class="mt-4">
                                <span class="text-muted small">¿No tienes cuenta?</span>
                                <a href="registro.jsp" class="small ms-1 text-decoration-none">Crear cuenta</a>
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
                        <h5 class="modal-title">No se pudo iniciar sesión</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                    </div>
                    <div class="modal-body">
                        <%= (modalErr != null ? modalErr : "")%>
                    </div>
                    <div class="modal-footer">
                        <button class="btn btn-secondary" data-bs-dismiss="modal">Intentar de nuevo</button>
                    </div>
                </div>
            </div>
        </div>

        <script>
            document.addEventListener("DOMContentLoaded", function () {
            <% if (modalErr != null) { %>
                new bootstrap.Modal(document.getElementById('modalError')).show();
            <% }%>
            });
        </script>

    </body>
</html>
