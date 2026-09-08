from docx import Document
from docx.oxml.ns import qn
from lxml import etree as ET
from copy import deepcopy
import os

# Ruta portable: la raiz del toolkit es la carpeta padre de /scripts (donde vive este .py).
# Asi funciona sin importar el nombre de la carpeta ni donde este clonado el repo.
TOOLKIT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEMPLATE_PATH = os.path.join(TOOLKIT_ROOT, ".kiro", "assets", "ddp-stage-prod-template.docx")

def create_ddp(ticket_number, scripts_list, output_dir):
    """
    Genera un DDP basado en el template existente.
    Busca la celda de 'Instancias DMS' y agrega los scripts dentro.
    """
    template_path = TEMPLATE_PATH
    
    doc = Document(template_path)
    tbl = doc.element.body.find(qn('w:tbl'))
    
    # Buscar todos los párrafos en la tabla
    all_paras = tbl.findall('.//' + qn('w:p'))
    
    # Encontrar el párrafo que contiene "Instancias DMS"
    instancias_para = None
    for p in all_paras:
        text = ''.join(t for t in p.itertext())
        if 'Instancias DMS' in text:
            instancias_para = p
            break
    
    if instancias_para is None:
        print("ERROR: No se encontro 'Instancias DMS' en el template")
        return None
    
    # Obtener la celda padre (w:tc) de ese párrafo
    parent_tc = instancias_para.getparent()
    
    # Buscar el párrafo vacío que está después de "Instancias DMS" dentro de la misma celda
    # y reemplazarlo/agregar los scripts
    paras_in_cell = parent_tc.findall(qn('w:p'))
    
    # Encontrar el índice del párrafo de Instancias DMS
    instancias_idx = None
    for i, p in enumerate(paras_in_cell):
        text = ''.join(t for t in p.itertext())
        if 'Instancias DMS' in text:
            instancias_idx = i
            break
    
    # Eliminar párrafos vacíos después de Instancias (limpiar lo que haya)
    if instancias_idx is not None:
        paras_to_remove = paras_in_cell[instancias_idx + 1:]
        for p in paras_to_remove:
            parent_tc.remove(p)
    
    # Agregar los scripts como nuevos párrafos dentro de la celda
    for idx, (script_name, description) in enumerate(scripts_list, 1):
        new_p = ET.SubElement(parent_tc, qn('w:p'))
        # Agregar propiedades del párrafo (estilo lista)
        pPr = ET.SubElement(new_p, qn('w:pPr'))
        pStyle = ET.SubElement(pPr, qn('w:pStyle'))
        pStyle.set(qn('w:val'), 'Prrafodelista')
        spacing = ET.SubElement(pPr, qn('w:spacing'))
        spacing.set(qn('w:after'), '0')
        
        # Agregar el run con el texto
        run = ET.SubElement(new_p, qn('w:r'))
        t = ET.SubElement(run, qn('w:t'))
        t.text = f'{idx}-  {script_name}'
        t.set(qn('xml:space'), 'preserve')
    
    # Guardar
    filename = f"DDP_STAGE_PROD_{ticket_number}.docx"
    output_path = os.path.join(output_dir, filename)
    doc.save(output_path)
    
    return output_path


if __name__ == "__main__":
    scripts = [
        ("recepcion-vehiculos.sql", "Creacion de tablas para recepcion de vehiculos"),
        ("recepcion-vehiculos-datos-tablas-tecnicas.sql", "INSERT de estados de recepcion")
    ]
    
    output_dir = os.path.join(TOOLKIT_ROOT, "erd-documents", "DMSDELIVER-XXXX")
    result = create_ddp("TEST8", scripts, output_dir)
    print(f"DDP generado: {result}")
