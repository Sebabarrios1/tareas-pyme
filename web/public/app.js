// Interfaz mínima: habla con la API a través de Nginx (/api/...).
const API = "/api";
const ESTADOS = ["ToDo", "Doing", "Done"];

const $ = (sel) => document.querySelector(sel);

function escapar(texto) {
  const div = document.createElement("div");
  div.textContent = texto ?? "";
  return div.innerHTML;
}

async function pedir(ruta, opciones = {}) {
  const resp = await fetch(API + ruta, {
    headers: { "Content-Type": "application/json" },
    ...opciones,
  });
  if (!resp.ok) throw new Error(`${resp.status} ${await resp.text()}`);
  return resp.status === 204 ? null : resp.json();
}

function tarjeta(t) {
  const i = ESTADOS.indexOf(t.estado);
  const li = document.createElement("li");
  li.innerHTML = `
    <strong>${escapar(t.titulo)}</strong>
    ${t.descripcion ? `<p>${escapar(t.descripcion)}</p>` : ""}
    <small>#${t.id} · ${escapar(t.responsable) || "sin asignar"}</small>
    <div class="acciones">
      ${i > 0 ? `<button data-mover="${ESTADOS[i - 1]}">←</button>` : ""}
      ${i < 2 ? `<button data-mover="${ESTADOS[i + 1]}">→</button>` : ""}
      <button data-borrar class="borrar">✕</button>
    </div>`;
  li.querySelectorAll("[data-mover]").forEach((b) =>
    b.addEventListener("click", () => mover(t.id, b.dataset.mover)));
  li.querySelector("[data-borrar]").addEventListener("click", () => borrar(t.id));
  return li;
}

async function cargar() {
  try {
    const [tareas, reporte, salud] = await Promise.all([
      pedir("/tareas"), pedir("/reportes/resumen"), pedir("/health"),
    ]);
    $("#estado-api").textContent = "API conectada";
    $("#estado-api").className = "pill ok";
    $("#pie").textContent = `Atendido por el contenedor ${salud.contenedor} · ${salud.base_de_datos}`;

    document.querySelectorAll(".columna").forEach((col) => {
      const lista = tareas.filter((t) => t.estado === col.dataset.estado);
      col.querySelector(".n").textContent = `(${lista.length})`;
      const ul = col.querySelector("ul");
      ul.replaceChildren(...lista.map(tarjeta));
    });

    const filas = reporte.por_responsable.map((r) =>
      `<tr><td>${escapar(r.responsable)}</td><td>${r.todo}</td><td>${r.doing}</td><td>${r.done}</td><td>${r.total}</td></tr>`).join("");
    $("#reporte").innerHTML = `
      <p><b>${reporte.total}</b> tareas · <b>${reporte.porcentaje_completado}%</b> completadas</p>
      <table><thead><tr><th>Responsable</th><th>ToDo</th><th>Doing</th><th>Done</th><th>Total</th></tr></thead>
      <tbody>${filas}</tbody></table>`;
  } catch (e) {
    $("#estado-api").textContent = "API sin conexión";
    $("#estado-api").className = "pill error";
    console.error(e);
  }
}

async function mover(id, estado) {
  await pedir(`/tareas/${id}/estado`, { method: "PATCH", body: JSON.stringify({ estado }) });
  cargar();
}

async function borrar(id) {
  if (!confirm(`¿Borrar la tarea #${id}?`)) return;
  await pedir(`/tareas/${id}`, { method: "DELETE" });
  cargar();
}

$("#form-tarea").addEventListener("submit", async (ev) => {
  ev.preventDefault();
  const datos = Object.fromEntries(new FormData(ev.target));
  await pedir("/tareas", { method: "POST", body: JSON.stringify(datos) });
  ev.target.reset();
  cargar();
});

// Adminer se publica en el puerto 8081 del mismo host (ver .env).
$("#link-adminer").href = `${location.protocol}//${location.hostname}:8081`;

cargar();
