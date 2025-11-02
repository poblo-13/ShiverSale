-- caso 1 analisis de factura
SELECT
    numfactura AS "NUMERO FACTURA",
    TO_CHAR(fecha, 'DD/MM/YYYY') AS "FECHA FACTURA",
    LPAD(rutcliente, 10, '0') AS "RUT CLIENTE",
    TO_CHAR(ROUND(neto), 'L999G999G999', 'NLS_CURRENCY=$') AS "NETO",
    TO_CHAR(ROUND(iva), 'L999G999G999', 'NLS_CURRENCY=$') AS "IVA",
    TO_CHAR(ROUND(total), 'L999G999G999', 'NLS_CURRENCY=$') AS "TOTAL",
    CASE codpago
        WHEN 1 THEN 'EFECTIVO'
        WHEN 2 THEN 'TARJETA DEBITO'
        WHEN 3 THEN 'TARJETA CREDITO'
        ELSE 'CHEQUE'
    END AS "FORMA PAGO",
    CASE
        WHEN NVL(total,0) BETWEEN 0 AND 50000 THEN 'Bajo'
        WHEN NVL(total,0) BETWEEN 50001 AND 100000 THEN 'Medio'
        WHEN NVL(total,0) > 100000 THEN 'Alto'
    END AS "CLASIFICACION TOTAL"
FROM factura
WHERE EXTRACT(YEAR FROM fecha) = EXTRACT(YEAR FROM SYSDATE) - 1
ORDER BY fecha DESC, neto DESC;

-- caso 2 clasificacion de clientes
SELECT
    RPAD(REVERSE(cl.rutcliente), 10, '*') AS "RUT_CLIENTE",
    cl.nombre AS "CLIENTE",
    NVL(TO_CHAR(cl.telefono), 'Sin teléfono') AS "FONO",
    NVL(c.descripcion, 'Sin comuna') AS "COMUNA",
    NVL(cl.mail, 'Correo no registrado') AS "EMAIL",
    NVL(SUBSTR(cl.mail, INSTR(cl.mail, '@') + 1), 'Correo no registrado') AS "DOMINIO",
    CASE
        WHEN (cl.saldo / NULLIF(cl.credito,0)) < 0.50 THEN 'Bueno'
        WHEN (cl.saldo / NULLIF(cl.credito,0)) BETWEEN 0.50 AND 0.80 THEN 'Regular'
        ELSE 'Crítico'
    END AS "CATEGORIA",
    CASE
        WHEN (cl.saldo / NULLIF(cl.credito,0)) < 0.50 THEN TO_CHAR(ROUND(cl.credito - cl.saldo), 'L999G999G999', 'NLS_CURRENCY=$')
        WHEN (cl.saldo / NULLIF(cl.credito,0)) BETWEEN 0.50 AND 0.80 THEN TO_CHAR(ROUND(cl.saldo), 'L999G999G999', 'NLS_CURRENCY=$')
        ELSE NULL
    END AS "DETALLE"
FROM cliente cl
LEFT JOIN comuna c ON cl.codcomuna = c.codcomuna
WHERE cl.estado = 'A'
  AND cl.credito > 0
ORDER BY cl.nombre ASC;

-- caso 3 stock de productos
SELECT
    codproducto AS "ID PRODUCTO",
    descripcion AS "DESCRIPCION",
    NVL(TO_CHAR(valorcompradolar), 'Sin registro') AS "VALOR COMPRA (USD)",
    TO_CHAR(ROUND(NVL(valorcompradolar, 0) * &TIPOCAMBIO_DOLAR), 'L999G999G999', 'NLS_CURRENCY=$') AS "VALOR COMPRA (CLP)",
    TO_CHAR(ROUND(vunitario), 'L999G999G999', 'NLS_CURRENCY=$') AS "VALOR UNITARIO",
    CASE
        WHEN totalstock IS NULL THEN 'Sin datos'
        WHEN totalstock < &UMBRAL_BAJO THEN '¡ALERTA stock muy bajo!'
        WHEN totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN '¡Reabastecer pronto!'
        WHEN totalstock > &UMBRAL_ALTO THEN 'OK'
    END AS "ALERTA STOCK",
    CASE
        WHEN totalstock > 80 THEN TO_CHAR(ROUND(vunitario * 0.10), 'L999G999G999', 'NLS_CURRENCY=$')
        ELSE NULL
    END AS "DESCUENTO"
FROM
    producto
WHERE
    LOWER(descripcion) LIKE '%zapato%'
    AND LOWER(procedencia) = 'i'
ORDER BY
    codproducto DESC;