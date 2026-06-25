import pyodbc
from fastapi import FastAPI

app = FastAPI()

conn_str = (
    "Driver={SQL Server};"
    "Server=localhost;"
    "Database=master;"
    "Trusted_Connection=yes;"
)

@app.get("/equipamentos")
def listar_equipamentos():
    try:
        conn = pyodbc.connect(conn_str)
        cursor = conn.cursor()
        cursor.execute("SELECT id, nome, setor, quantidade FROM Equipamentos")
        
        rows = cursor.fetchall()
        resultado = []
        for row in rows:
            resultado.append({
                "id": row[0],
                "nome": row[1],
                "setor": row[2],
                "quantidade": row[3]
            })
        conn.close()
        return resultado
    except Exception as e:
        return {"erro": str(e)}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="127.0.0.1", port=8000)