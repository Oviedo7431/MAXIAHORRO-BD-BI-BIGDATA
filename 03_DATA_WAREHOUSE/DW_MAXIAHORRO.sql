
USE DW_MAXIAHORRO;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    /* =========================================
       1. DIMENSION FECHA
       ========================================= */

    CREATE TABLE dbo.DimFecha (
        FechaKey INT NOT NULL PRIMARY KEY,
        Fecha DATE NOT NULL UNIQUE,
        Anio SMALLINT NOT NULL,
        Trimestre TINYINT NOT NULL,
        Mes TINYINT NOT NULL,
        NombreMes NVARCHAR(20) NOT NULL,
        Dia TINYINT NOT NULL
    );

    /* =========================================
       2. DIMENSION PRODUCTO
       ========================================= */

    CREATE TABLE dbo.DimProducto (
        ProductoKey INT IDENTITY(1,1) PRIMARY KEY,
        ID_Producto INT NOT NULL UNIQUE,
        Nombre NVARCHAR(255) NOT NULL,
        ID_Categoria INT NOT NULL,
        NombreCategoria NVARCHAR(255) NOT NULL
    );

    /* =========================================
       3. DIMENSION CLIENTE
       ========================================= */

    CREATE TABLE dbo.DimCliente (
        ClienteKey INT IDENTITY(1,1) PRIMARY KEY,
        DNI_Cliente CHAR(10) NOT NULL UNIQUE,
        Nombre NVARCHAR(255) NOT NULL,
        Apellido NVARCHAR(255) NOT NULL,
        Ciudad NVARCHAR(255) NULL
    );

    /* =========================================
       4. DIMENSION VENDEDOR
       ========================================= */

    CREATE TABLE dbo.DimVendedor (
        VendedorKey INT IDENTITY(1,1) PRIMARY KEY,
        ID_Vendedor CHAR(10) NOT NULL UNIQUE,
        NombreCompleto NVARCHAR(520) NOT NULL,
        Ciudad NVARCHAR(255) NULL
    );

    /* =========================================
       5. DIMENSION PROVEEDOR
       ========================================= */

    CREATE TABLE dbo.DimProveedor (
        ProveedorKey INT IDENTITY(1,1) PRIMARY KEY,
        RUC CHAR(11) NOT NULL UNIQUE,
        Nombre NVARCHAR(255) NULL,
        Email NVARCHAR(255) NULL
    );

    /* =========================================
       6. TABLA DE HECHOS: VENTAS
       ========================================= */

    CREATE TABLE dbo.FactVentaDetalle (
        Nro_Venta INT NOT NULL,
        FechaKey INT NOT NULL,
        ProductoKey INT NOT NULL,
        ClienteKey INT NOT NULL,
        VendedorKey INT NOT NULL,

        PrecioUnitario DECIMAL(10,2) NOT NULL,
        Cantidad INT NOT NULL,

        ImporteVenta AS
            (PrecioUnitario * Cantidad) PERSISTED,

        CONSTRAINT PK_FactVentaDetalle
            PRIMARY KEY (Nro_Venta, ProductoKey),

        CONSTRAINT FK_FVD_Fecha
            FOREIGN KEY (FechaKey)
            REFERENCES dbo.DimFecha(FechaKey),

        CONSTRAINT FK_FVD_Producto
            FOREIGN KEY (ProductoKey)
            REFERENCES dbo.DimProducto(ProductoKey),

        CONSTRAINT FK_FVD_Cliente
            FOREIGN KEY (ClienteKey)
            REFERENCES dbo.DimCliente(ClienteKey),

        CONSTRAINT FK_FVD_Vendedor
            FOREIGN KEY (VendedorKey)
            REFERENCES dbo.DimVendedor(VendedorKey),

        CONSTRAINT CK_FVD_Cantidad
            CHECK (Cantidad > 0),

        CONSTRAINT CK_FVD_Precio
            CHECK (PrecioUnitario >= 0)
    );

    /* =========================================
       7. TABLA DE HECHOS: ENTREGAS
       ========================================= */

    CREATE TABLE dbo.FactEntrega (
        ProductoKey INT NOT NULL,
        ProveedorKey INT NOT NULL,
        FechaKey INT NOT NULL,

        PrecioEntrega DECIMAL(10,2) NOT NULL,
        Cantidad INT NOT NULL,

        ImporteEntrega AS
            (PrecioEntrega * Cantidad) PERSISTED,

        CONSTRAINT PK_FactEntrega
            PRIMARY KEY (ProductoKey, ProveedorKey, FechaKey),

        CONSTRAINT FK_FE_Producto
            FOREIGN KEY (ProductoKey)
            REFERENCES dbo.DimProducto(ProductoKey),

        CONSTRAINT FK_FE_Proveedor
            FOREIGN KEY (ProveedorKey)
            REFERENCES dbo.DimProveedor(ProveedorKey),

        CONSTRAINT FK_FE_Fecha
            FOREIGN KEY (FechaKey)
            REFERENCES dbo.DimFecha(FechaKey),

        CONSTRAINT CK_FE_Cantidad
            CHECK (Cantidad > 0),

        CONSTRAINT CK_FE_Precio
            CHECK (PrecioEntrega >= 0)
    );

    COMMIT TRANSACTION;

    PRINT 'Data Mart creado correctamente.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
