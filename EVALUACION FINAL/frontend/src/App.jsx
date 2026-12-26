import { useEffect, useState } from "react";

const API = window.location.hostname.includes("github.dev")
  ? window.location.origin.replace("-5173.", "-8000.")
  : "http://127.0.0.1:8000";

export default function App() {
  const [sin, setSin] = useState(true);
  const [res, setRes] = useState(null);
  const [top, setTop] = useState([]);

  useEffect(() => {
    fetch(`${API}/p4/resumen?excluir_atipico=${sin}`).then(r => r.json()).then(setRes);
    fetch(`${API}/p4/pareto?excluir_atipico=${sin}`).then(r => r.json()).then(setTop);
  }, [sin]);

  return (
    <div style={{ fontFamily: "sans-serif", padding: 20 }}>
      <h2>Clínica Aleph — Pregunta P4 (Pareto y Carga Crónica)</h2>
      <label><input type="checkbox" checked={sin} onChange={e => setSin(e.target.checked)} /> Excluir atípico PK-03192</label>
      {res && <p><b>Atenciones:</b> {res.total_atenciones} | <b>Pacientes activos:</b> {res.pacientes_activos} | <b>80% concentrado en:</b> {res.pacientes_concentran_80} pacientes ({res.porcentaje_activos_80}%)</p>}
      {top.map(p => (
        <div key={p.id_paciente} style={{ margin: "6px 0" }}>
          <b>{p.id_paciente}</b>: {p.atenciones} atenciones ({p.porcentaje_acumulado}% acum.)
          <div style={{ background: "#2563eb", height: 12, width: `${p.porcentaje_acumulado * 3}px` }} />
        </div>
      ))}
      <p><b>Conclusión:</b> Sin PK-03192, 13 de 25 pacientes activos (52%) concentran el 80% de las atenciones, liderados por pacientes crónicos.</p>
    </div>
  );
}
