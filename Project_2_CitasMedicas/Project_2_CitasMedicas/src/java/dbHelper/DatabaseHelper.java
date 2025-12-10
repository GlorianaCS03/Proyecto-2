package dbHelper;

import ClassPackage.Usuario;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DatabaseHelper {

    Connection conn;

    //Conexión con la base de datos
    public DatabaseHelper() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost/sistemaCitasMedicas", "root", "admin$1234");
        } catch (ClassNotFoundException ex) {
            throw new RuntimeException("Class not found", ex);
        } catch (SQLException ex) {
            throw new RuntimeException("SQL Exception", ex);
        }
    }

    public void Close() throws SQLException {
        try {
            conn.close();
        } catch (SQLException ex) {
            throw ex;
        }
    }

    //USUARIO
    //Insertar usuario nuevo (paciente o médico)
    public void insertUsuario(Usuario usuario) {
        String sql = "INSERT INTO Usuarios (nombre, correo, `contraseña`, rol, especialidad, telefono, direccion) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, usuario.getNombre());
            ps.setString(2, usuario.getCorreo());
            ps.setString(3, usuario.getPassword());
            ps.setString(4, (usuario.getRol() == null || usuario.getRol().isBlank()) ? "paciente" : usuario.getRol());
            ps.setString(5, usuario.getEspecialidad());
            ps.setString(6, usuario.getTelefono());
            ps.setString(7, usuario.getDireccion());
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar usuario", ex);
        }
    }

    //Validar login
    public ResultSet validarLogin(String correo, String password) {
        try {
            String sql = "SELECT * FROM Usuarios WHERE correo = ? AND `contraseña` = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, correo);
            ps.setString(2, password);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al validar login", ex);
        }
    }

    //Verificar si el correo ya existe
    public boolean correoExiste(String correo) {
        String sql = "SELECT 1 FROM Usuarios WHERE correo = ? LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, correo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException ex) {
            throw new RuntimeException("Error verificando correo", ex);
        }
    }

    //Obtener todos los médicos por especialidad
    public ResultSet getMedicosPorEspecialidad(String especialidad) {
        try {
            String sql = "SELECT * FROM Usuarios WHERE rol = 'medico' AND especialidad = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, especialidad);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener médicos por especialidad", ex);
        }
    }

    //Devuelve los horarios del médico para una fecha concreta
    public ResultSet getHorariosMedicoEnFecha(int idMedico, String fecha) {
        String sql = "SELECT id_horario, id_medico, fecha, hora_inicio, hora_fin "
                + "FROM Horarios "
                + "WHERE id_medico = ? AND fecha = ?";
        try {
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            ps.setString(2, fecha); // formato 'YYYY-MM-DD'
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener horarios del médico", ex);
        }
    }

    //CITAS
    //Insertar nueva cita 
    public void insertCita(int idPaciente, int idMedico, String fecha, String hora, String estado) {
        String sql = "INSERT INTO Citas (id_paciente, id_medico, fecha, hora, estado) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idPaciente);
            ps.setInt(2, idMedico);
            ps.setString(3, fecha);
            ps.setString(4, hora);
            ps.setString(5, estado);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar cita", ex);
        }
    }

    //Validar solo una cita a la misma hora.
    public synchronized boolean crearCitaSiDisponible(int idPaciente, int idMedico, String fecha, String hora, String estado) {
        String sqlVerificar = "SELECT 1 FROM Citas WHERE id_medico = ? AND fecha = ? AND hora = ? AND estado <> 'cancelada' LIMIT 1";
        String sqlInsertar = "INSERT INTO Citas (id_paciente, id_medico, fecha, hora, estado) VALUES (?, ?, ?, ?, ?)";
        try {
            //verificar
            try (PreparedStatement psVer = conn.prepareStatement(sqlVerificar)) {
                psVer.setInt(1, idMedico);
                psVer.setString(2, fecha);
                psVer.setString(3, hora);
                try (ResultSet rs = psVer.executeQuery()) {
                    if (rs.next()) {
                        return false;
                    }
                }
            }
            //insertar
            try (PreparedStatement psIns = conn.prepareStatement(sqlInsertar)) {
                psIns.setInt(1, idPaciente);
                psIns.setInt(2, idMedico);
                psIns.setString(3, fecha);
                psIns.setString(4, hora);
                psIns.setString(5, estado);
                psIns.executeUpdate();
            }
            return true;
        } catch (SQLException ex) {
            throw new RuntimeException("Error creando cita (sync)", ex);
        }
    }

    //Actualizar estado de una cita (pendiente, confirmada, cancelada, etc.)
    public void updateEstadoCita(int idCita, String nuevoEstado) {
        String sql = "UPDATE Citas SET estado = ? WHERE id_cita = ?";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nuevoEstado);
            ps.setInt(2, idCita);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al actualizar estado de la cita", ex);
        }
    }

    //Reprogramar cita (cambiar fecha y hora)
    public void reprogramarCita(int idCita, String nuevaFecha, String nuevaHora) {
        String sql = "UPDATE Citas SET fecha = ?, hora = ? WHERE id_cita = ?";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nuevaFecha);
            ps.setString(2, nuevaHora);
            ps.setInt(3, idCita);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al reprogramar cita", ex);
        }
    }

    //Obtener citas de un paciente
    public ResultSet getCitasDePaciente(int idPaciente) {
        try {
            String sql = "SELECT c.id_cita, c.fecha, c.hora, c.estado, "
                    + "u.nombre AS nombre_medico, u.especialidad "
                    + "FROM Citas c "
                    + "JOIN Usuarios u ON c.id_medico = u.id_usuario "
                    + "WHERE c.id_paciente = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idPaciente);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener citas del paciente", ex);
        }
    }

    //Obtener citas de un médico
    public ResultSet getCitasDeMedico(int idMedico) {
        try {
            String sql = "SELECT c.id_cita, c.fecha, c.hora, c.estado, "
                    + "u.nombre AS nombre_paciente "
                    + "FROM Citas c "
                    + "JOIN Usuarios u ON c.id_paciente = u.id_usuario "
                    + "WHERE c.id_medico = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener citas del médico", ex);
        }
    }

    //Eliminar cita
    public void deleteCita(int idCita) {
        try (PreparedStatement ps = conn.prepareStatement("DELETE FROM Citas WHERE id_cita = ?")) {
            ps.setInt(1, idCita);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al eliminar cita", ex);
        }
    }

    //HISTORIAL DE CONSULTAS
    //Insertar registro en historial
    public void insertHistorial(int idCita, int idPaciente, int idMedico, String notas) {
        String sql = "INSERT INTO Historial (id_cita, id_paciente, id_medico, notas) "
                + "VALUES (?, ?, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idCita);
            ps.setInt(2, idPaciente);
            ps.setInt(3, idMedico);
            ps.setString(4, notas);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar historial", ex);
        }
    }

    //Obtener historial de un paciente
    public ResultSet getHistorialDePaciente(int idPaciente) {
        String sql = "SELECT c.id_cita, c.fecha, c.hora, c.estado, "
                + "u.nombre AS nombre_medico, u.especialidad, "
                + "h.notas "
                + "FROM Citas c "
                + "JOIN Usuarios u ON c.id_medico = u.id_usuario "
                + "LEFT JOIN Historial h ON h.id_cita = c.id_cita "
                + "AND h.id_paciente = c.id_paciente "
                + "WHERE c.id_paciente = ? "
                + "ORDER BY c.fecha DESC, c.hora DESC";

        try {
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idPaciente);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener historial del paciente", ex);
        }
    }

    //Obtener historial de pacientes atendidos por un médico
    public ResultSet getHistorialDeMedico(int idMedico) {
        String sql = "SELECT c.id_cita, c.id_paciente, c.fecha, c.hora, c.estado, "
                + "u.nombre AS nombre_paciente, "
                + "h.id_historial, h.notas "
                + "FROM Citas c "
                + "JOIN Usuarios u ON c.id_paciente = u.id_usuario "
                + "LEFT JOIN Historial h ON h.id_cita = c.id_cita "
                + "AND h.id_paciente = c.id_paciente "
                + "AND h.id_medico = ? "
                + "WHERE c.id_medico = ? "
                + "ORDER BY c.fecha DESC, c.hora DESC";

        try {
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico); // para h.id_medico = ?
            ps.setInt(2, idMedico); // para c.id_medico = ?
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener historial del médico", ex);
        }
    }

    //NOTIFICACIONES
    //Insertar notificación
    public void insertNotificacion(int idUsuario, Integer idCita, String accion, java.sql.Timestamp fechaHora) {
        String sql = "INSERT INTO Notificaciones (id_usuario, id_cita, accion, fecha_hora) VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            if (idCita == null) {
                ps.setNull(2, java.sql.Types.INTEGER);
            } else {
                ps.setInt(2, idCita);
            }
            ps.setString(3, accion);
            ps.setTimestamp(4, fechaHora);
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar notificación", ex);
        }
    }

    //Notificaciones de un usuario
    public ResultSet getNotificacionesDeUsuario(int idUsuario) {
        String sql = "SELECT id_notificacion, id_cita, accion, fecha_hora "
                + "FROM Notificaciones "
                + "WHERE id_usuario = ? "
                + "ORDER BY fecha_hora DESC";
        try {
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener notificaciones", ex);
        }
    }

    //Obtiene todas las especialidades
    public ResultSet getEspecialidades() {
        try {
            PreparedStatement ps = conn.prepareStatement("SELECT id_especialidad, nombre FROM Especialidades ORDER BY nombre");
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener especialidades", ex);
        }
    }

    //Valida que el código de acceso de la especialidad sea correcto
    public boolean validarCodigoEspecialidad(String nombreEspecialidad, String codigo) {
        String sql = "SELECT 1 FROM Especialidades WHERE nombre = ? AND codigo_acceso = ? LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombreEspecialidad);
            ps.setString(2, codigo);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException ex) {
            throw new RuntimeException("Error verificando código de especialidad", ex);
        }
    }

    //Verifica si ya existe un médico con esa especialidad 
    public boolean existeMedicoConEspecialidad(String especialidad) {
        String sql = "SELECT 1 FROM Usuarios WHERE rol = 'medico' AND especialidad = ? LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, especialidad);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException ex) {
            throw new RuntimeException("Error verificando existencia de médico por especialidad", ex);
        }
    }

    //HORARIOS
    //Insertar un nuevo bloque de horario para un médico
    public void insertHorario(int idMedico, String fecha, String horaInicio, String horaFin) {
        String sql = "INSERT INTO Horarios (id_medico, fecha, hora_inicio, hora_fin) "
                + "VALUES (?, ?, ?, ?)";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idMedico);
            ps.setString(2, fecha);       
            ps.setString(3, horaInicio);  
            ps.setString(4, horaFin);     
            ps.executeUpdate();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al insertar horario", ex);
        }
    }

    //Obtener todos los horarios del médico (para mostrarlos en su panel)
    public ResultSet getHorariosDeMedico(int idMedico) {
        String sql = "SELECT id_horario, fecha, hora_inicio, hora_fin "
                + "FROM Horarios "
                + "WHERE id_medico = ? "
                + "ORDER BY fecha, hora_inicio";

        try {
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idMedico);
            return ps.executeQuery();
        } catch (SQLException ex) {
            throw new RuntimeException("Error al obtener horarios del médico", ex);
        }
    }

}
