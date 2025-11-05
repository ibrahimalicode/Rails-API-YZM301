describe("LMS API Endpoints with Table", () => {
  const apiBase = "/api";

  // Utility to render table in Cypress UI
  const renderTable = (title, data) => {
    // Add a container div if not exists
    if (!document.getElementById("cypress-table-container")) {
      const container = document.createElement("div");
      container.id = "cypress-table-container";
      container.style.padding = "20px";
      container.style.fontFamily = "Arial";
      document.body.prepend(container);
    }

    const container = document.getElementById("cypress-table-container");
    container.innerHTML += `<h2>${title}</h2>`;

    if (Array.isArray(data)) {
      const keys = Object.keys(data[0] || {});
      const table = document.createElement("table");
      table.border = "1";
      table.style.borderCollapse = "collapse";
      table.style.marginBottom = "20px";

      // Header
      const thead = document.createElement("thead");
      const tr = document.createElement("tr");
      keys.forEach((k) => {
        const th = document.createElement("th");
        th.textContent = k;
        th.style.padding = "5px 10px";
        tr.appendChild(th);
      });
      thead.appendChild(tr);
      table.appendChild(thead);

      // Body
      const tbody = document.createElement("tbody");
      data.forEach((row) => {
        const tr = document.createElement("tr");
        keys.forEach((k) => {
          const td = document.createElement("td");
          td.textContent = row[k];
          td.style.padding = "5px 10px";
          tr.appendChild(td);
        });
        tbody.appendChild(tr);
      });
      table.appendChild(tbody);

      container.appendChild(table);
    } else {
      container.innerHTML += `<pre>${JSON.stringify(data, null, 2)}</pre>`;
    }
  };

  it("GET /courses", () => {
    cy.request("GET", `${apiBase}/courses`).then((res) => {
      expect(res.status).to.eq(200);
      renderTable("Courses", res.body);
    });
  });

  it("GET /lessons", () => {
    cy.request("GET", `${apiBase}/lessons`).then((res) => {
      expect(res.status).to.eq(200);
      renderTable("Lessons", res.body);
    });
  });

  it("GET /assignments", () => {
    cy.request("GET", `${apiBase}/assignments`).then((res) => {
      expect(res.status).to.eq(200);
      renderTable("Assignments", res.body);
    });
  });

  it("GET /users", () => {
    cy.request("GET", `${apiBase}/users`).then((res) => {
      expect(res.status).to.eq(200);
      renderTable("Users", res.body);
    });
  });

  it("GET /enrollments", () => {
    cy.request("GET", `${apiBase}/enrollments`).then((res) => {
      expect(res.status).to.eq(200);
      renderTable("Enrollments", res.body);
    });
  });

  it("POST /courses creates a new course", () => {
    const newCourse = {
      title: "New Course",
      description: "created via Cypress",
    };
    cy.request("POST", `${apiBase}/courses`, newCourse).then((res) => {
      expect(res.status).to.eq(200);
      expect(res.body.title).to.eq("New Course");
    });
  });

  // new test: create then delete a course
  it("creates a course then deletes it", () => {
    const payload = {
      title: `Temp Course ${Date.now()}`,
      description: "to be deleted",
    };
    cy.request("POST", `${apiBase}/courses`, payload).then((createRes) => {
      expect([200, 201]).to.include(createRes.status);
      const id = createRes.body.id;
      expect(id).to.exist;

      // delete the created course
      cy.request({
        method: "DELETE",
        url: `${apiBase}/courses/${id}`,
      }).then((delRes) => {
        expect([200, 204]).to.include(delRes.status);

        // confirm deletion - allow 404 / not found
        cy.request({
          method: "GET",
          url: `${apiBase}/courses/${id}`,
          failOnStatusCode: false,
        }).then((getRes) => {
          expect([404, 410, 204]).to.include(getRes.status);
        });
      });
    });
  });
});
