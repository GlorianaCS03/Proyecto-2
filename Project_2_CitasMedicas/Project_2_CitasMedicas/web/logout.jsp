<
<%@ page contentType="text/html; charset=UTF-8" %>
<%
    //Cerrar la sesión actual
    if (session != null) {
        session.invalidate();
    }
    //Y redirigir al login
    response.sendRedirect("login.jsp");
%>
