Cypress.on("window:before:load", (win) => {
  const style = win.document.createElement("style");
  style.textContent = `
    #cypress-table-container { max-height: 80vh; overflow-y: auto; padding: 10px; }
    table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
    th, td { border: 1px solid #ccc; padding: 5px 10px; text-align: left; }
  `;
  win.document.head.appendChild(style);
});
