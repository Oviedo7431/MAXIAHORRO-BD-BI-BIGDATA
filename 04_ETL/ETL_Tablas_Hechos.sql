
USE DW_MAXIAHORRO;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    /* =========================================
       1. CARGAR HECHOS DE VENTAS
       ========================================= */

    INSERT INTO dbo.FactVentaDetalle (
        Nro_Venta,
        FechaKey,
        ProductoKey,
        ClienteKey,
        VendedorKey,
        PrecioUnitario,
        Cantidad
    )
    SELECT
        V.Nro_Venta,
        DF.FechaKey,
        DP.ProductoKey,
        DC.ClienteKey,
        DV.VendedorKey,
        DDV.Precio,
        DDV.Cantidad
    FROM MAXIAHORRO.dbo.Venta V
    INNER JOIN MAXIAHORRO.dbo.DetalleVenta DDV
        ON V.Nro_Venta = DDV.Nro_Venta
    INNER JOIN dbo.DimFecha DF
        ON V.Fecha_Venta = DF.Fecha
    INNER JOIN dbo.DimProducto DP
        ON DDV.ID_Producto = DP.ID_Producto
    INNER JOIN dbo.DimCliente DC
        ON V.DNI_Cliente = DC.DNI_Cliente
    INNER JOIN dbo.DimVendedor DV
        ON V.ID_Vendedor = DV.ID_Vendedor
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.FactVentaDetalle F
        WHERE F.Nro_Venta = V.Nro_Venta
          AND F.ProductoKey = DP.ProductoKey
    );

    /* =========================================
       2. CARGAR HECHOS DE ENTREGAS
       ========================================= */

    INSERT INTO dbo.FactEntrega (
        ProductoKey,
        ProveedorKey,
        FechaKey,
        PrecioEntrega,
        Cantidad
    )
    SELECT
        DP.ProductoKey,
        DPR.ProveedorKey,
        DF.FechaKey,
        DDP.Precio,
        DDP.Cantidad
    FROM MAXIAHORRO.dbo.DetalleProducto DDP
    INNER JOIN dbo.DimProducto DP
        ON DDP.ID_Producto = DP.ID_Producto
    INNER JOIN dbo.DimProveedor DPR
        ON DDP.RUC = DPR.RUC
    INNER JOIN dbo.DimFecha DF
        ON DDP.Fecha_Entrega = DF.Fecha
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.FactEntrega F
        WHERE F.ProductoKey = DP.ProductoKey
          AND F.ProveedorKey = DPR.ProveedorKey
          AND F.FechaKey = DF.FechaKey
    );

    COMMIT TRANSACTION;

    PRINT 'Las dos tablas de hechos fueron cargadas correctamente.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
