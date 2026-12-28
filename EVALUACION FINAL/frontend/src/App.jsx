import { useEffect, useState } from "react";

const API = window.location.hostname.includes("github.dev")
  ? window.location.origin.replace("-5173.", "-8000.")
  : "http://127.0.0.1:8000";

export default function App() {
  const [sin, setSin] = useState(true);
  const [res, setRes] = useState(null);
  const [par, setPar] = useState([]);
  const [cro, setCro] = useState([]);
  const [err, setErr] = useState("");

  useEffect(() => {
    setErr("");
    const q = `?excluir_atipico=${sin}`;
    Promise.all([
      fetch(`${API}/p4/resumen${q}`).then(r => r.json()),
      fetch(`${API}/p4/pareto${q}`).then(r => r.json()),
      fetch(`${API}/p4/cronicos${q}`).then(r => r.json()),
    ])
      .then(([r1, r2, r3]) => { setRes(r1); setPar(r2); setCro(r3); })
      .catch(() => setErr("No se pudo conectar al backend en " + API));
  }, [sin]);

  const maxAt = par.length ? Math.max(...par.map(p => p.atenciones)) : 1;

  return (
    <div style={{ fontFamily: "system-ui, sans-serif", maxWidth: 960, margin: "24px auto", padding: 20, color: "#1e293b" }}>
      <header style={{ background: "#0f172a", color: "white", padding: 20, borderRadius: 10, marginBottom: 16 }}>
        <h2 style={{ margin: 0 }}>Clínica Aleph — P4: Concentración de Atenciones y Carga Crónica</h2>
        <p style={{ margin: "6px 0 0", color: "#cbd5e1", fontSize: 14 }}>¿Qué pacientes concentran el 80 % de las atenciones? Rol de las patologías crónicas</p>
      </header>

      <label style={{ display: "inline-block", background: "#f1f5f9", padding: "10px 14px", borderRadius: 8, marginBottom: 16, cursor: "pointer", fontWeight: 600 }}>
        <input type="checkbox" checked={sin} onChange={e => setSin(e.target.checked)} /> Excluir paciente atípico (PK-03192)
      </label>

      {err && <div style={{ background: "#fee2e2", color: "#991b1b", padding: 12, borderRadius: 8, marginBottom: 16 }}>{err}</div>}

      {res && (
        <div style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: 12, marginBottom: 24 }}>
          <div style={box}><small>Atenciones Analizadas</small><div style={num}>{res.total_atenciones}</div></div>
          <div style={box}><small>Pacientes Activos / Inscritos</small><div style={num}>{res.pacientes_activos} / {res.total_inscritos}</div></div>
          <div style={box}><small>Concentran el 80 %</small><div style={{ ...num, color: "#dc2626" }}>{res.pacientes_concentran_80} pac. ({res.porcentaje_activos_80}%)</div></div>
        </div>
      )}

      <h3>Curva de Pareto — Top Pacientes por Atenciones</h3>
      <div style={{ ...box, marginBottom: 24 }}>
        {par.map(p => (
          <div key={p.id_paciente} style={{ display: "flex", alignItems: "center", gap: 10, marginBottom: 6, fontSize: 13 }}>
            <span style={{ width: 85, fontWeight: 600 }}>{p.id_paciente}</span>
            <div style={{ flex: 1, background: "#e2e8f0", borderRadius: 4, height: 18 }}>
              <div style={{ width: `${(p.atenciones / maxAt) * 100}%`, background: p.porcentaje_acumulado <= 80 ? "#dc2626" : "#2563eb", height: "100%", borderRadius: 4 }} />
            </div>
            <span style={{ width: 130, textAlign: "right" }}>{p.atenciones} at. ({p.porcentaje_acumulado}% acum.)</span>
          </div>
        ))}
      </div>

      <h3>Impacto de Patologías Crónicas (HTA, Diabetes, Asma)</h3>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        <div style={box}>
          {cro.map(c => (
            <div key={c.grupo} style={{ marginBottom: 12 }}>
              <strong>{c.grupo}:</strong> {c.total_atenciones} atenciones ({c.pacientes_unicos} pac., prom. {c.promedio_por_paciente} at./pac.)
            </div>
          ))}
        </div>
        <div style={box}>
          <strong>Conclusión:</strong> Excluyendo <code>PK-03192</code> (8.453 atenciones; 89,0 % del total limpio), apenas <strong>8 pacientes activos</strong> concentran el 80 % de las 1.047 atenciones restantes, con mayor recurrencia en pacientes con patologías crónicas (HTA, diabetes, asma).
        </div>
      </div>
    </div>
  );
}
const box = { background: "#fff", border: "1px solid #e2e8f0", padding: 16, borderRadius: 8 };
const num = { fontSize: 22, fontWeight: 700, marginTop: 4 };
