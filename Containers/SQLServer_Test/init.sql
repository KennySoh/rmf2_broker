USE [master]
GO
/****** Object:  Database [RMF2-Database]    Script Date: 13/5/2024 1:26:51 pm ******/
CREATE DATABASE [RMF2-Database]
 CONTAINMENT = NONE;
GO

USE [RMF2-Database]
GO
/****** Object:  User [RMF_USER]    Script Date: 13/5/2024 1:26:51 pm ******/


create view [dbo].[RMF2_DATA_DICTIONARY] as 
SELECT
	IC.TABLE_SCHEMA,
	IC.TABLE_NAME,
	oo.table_type,
	IC.ORDINAL_POSITION,
    IC.COLUMN_NAME,
    IC.Data_TYPE,
    EP.[Value] as [MS_Description],
    IC.IS_NULLABLE,
	case when data_type='text' then null else IC.CHARACTER_MAXIMUM_LENGTH end Length
 FROM
    INFORMATION_SCHEMA.COLUMNS IC
    INNER JOIN sys.columns sc ON OBJECT_ID(QUOTENAME(IC.TABLE_SCHEMA) + '.' + QUOTENAME(IC.TABLE_NAME)) = sc.[object_id] AND IC.COLUMN_NAME = sc.name
    LEFT OUTER JOIN sys.extended_properties EP ON sc.[object_id] = EP.major_id AND sc.[column_id] = EP.minor_id AND EP.name = 'MS_Description' AND EP.class = 1 
    left outer join INFORMATION_SCHEMA.TABLES OO on IC.TABLE_SCHEMA = OO.TABLE_SCHEMA and IC.TABLE_NAME=oo.TABLE_NAME
    
GO
/****** Object:  Table [dbo].[RMF2_BillOfMaterials]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_BillOfMaterials](
	[ParentSKU_ID] [varchar](128) NOT NULL,
	[ComponentSKU] [varchar](128) NOT NULL,
	[ConversionRatio] [float] NULL,
	[description] [text] NULL,
 CONSTRAINT [PK_BillOfMaterials] PRIMARY KEY CLUSTERED 
(
	[ParentSKU_ID] ASC,
	[ComponentSKU] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_CustomerMaster]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_CustomerMaster](
	[ID] [uniqueidentifier] NOT NULL,
	[CustomerCode] [varchar](128) NOT NULL,
	[CustomerName] [varchar](200) NOT NULL,
	[Organization] [varchar](128) NULL,
	[POC] [varchar](128) NULL,
 CONSTRAINT [PK_RMF2_CustomerMaster] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_ProcessRecipe]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_ProcessRecipe](
	[SKU] [varchar](128) NOT NULL,
	[ProcessID] [varchar](128) NOT NULL,
	[Step] [int] NOT NULL,
	[ResType] [varchar](128) NULL,
	[Duration] [numeric](10, 5) NULL,
	[LotSize] [numeric](10, 5) NULL,
 CONSTRAINT [PK_RMF2_ProcessRecipe] PRIMARY KEY CLUSTERED 
(
	[ProcessID] ASC,
	[Step] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_ResourceMaster]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_ResourceMaster](
	[ResID] [varchar](128) NOT NULL,
	[ResType] [varchar](128) NOT NULL,
	[ResName] [varchar](128) NOT NULL,
	[Status] [varchar](64) NULL,
	[Location] [varchar](128) NULL,
 CONSTRAINT [PK_RMF2_ResourceMaster] PRIMARY KEY CLUSTERED 
(
	[ResID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_ResourceSchedule]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_ResourceSchedule](
	[ResourceID] [varchar](128) NULL,
	[EventID] [varchar](128) NOT NULL,
	[StartTime] [datetime] NULL,
	[EndTime] [datetime] NULL,
	[EventName] [varchar](128) NULL,
	[Description] [text] NULL,
	[Availabilty] [varchar](8) NULL,
 CONSTRAINT [PK_ResourceSchedule] PRIMARY KEY CLUSTERED 
(
	[EventID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_ResourceType]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_ResourceType](
	[ResourceType] [varchar](128) NOT NULL,
	[Description] [text] NULL,
 CONSTRAINT [PK_RMF2_ResourceType] PRIMARY KEY CLUSTERED 
(
	[ResourceType] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_SalesOrder]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_SalesOrder](
	[OrderID] [varchar](128) NOT NULL,
	[OrderTime] [datetime] NOT NULL,
	[CustomerID] [varchar](128) NULL,
	[Status] [varchar](64) NOT NULL,
	[Deadline] [datetime] NULL,
	[EstimatedEndTime] [datetime] NULL,
 CONSTRAINT [PK_RMF2_SalesOrder] PRIMARY KEY CLUSTERED 
(
	[OrderID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_SalesOrderDtls]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_SalesOrderDtls](
	[OrderID] [varchar](128) NOT NULL,
	[LineNum] [varchar](32) NOT NULL,
	[ProductSKU] [varchar](128) NOT NULL,
	[Qty] [numeric](10, 5) NOT NULL,
	[Status] [varchar](64) NOT NULL,
 CONSTRAINT [PK_RMF2_SalesOrderDtls] PRIMARY KEY CLUSTERED 
(
	[OrderID] ASC,
	[LineNum] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_SkuMaster]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_SkuMaster](
	[SKU_ID] [varchar](128) NOT NULL,
	[Name] [varchar](128) NOT NULL,
	[Description] [text] NULL,
	[PackageWidth] [numeric](10, 5) NULL,
	[PackageLength] [numeric](10, 5) NULL,
	[PackageHeight] [numeric](10, 5) NULL,
	[PackageWeight] [numeric](10, 5) NULL,
	[UOM] [varchar](10) NULL,
	[MinOrderQty] [numeric](10, 5) NOT NULL,
	[MinProdQty] [numeric](10, 5) NOT NULL,
 CONSTRAINT [PK_RMF2_SkuMaster] PRIMARY KEY CLUSTERED 
(
	[SKU_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_WorkOrder]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_WorkOrder](
	[WorkOrderID] [varchar](128) NULL,
	[OrderTime] [datetime] NULL,
	[Status] [varchar](16) NULL,
	[ProcessID] [varchar](128) NULL,
	[Step] [int] NULL,
	[ResourceID] [varchar](128) NULL,
	[EstimateStartTime] [datetime] NULL,
	[EstimateEndTime] [datetime] NULL,
	[Deadline] [datetime] NULL,
	[ActualStartTime] [datetime] NULL,
	[ActualEndTime] [datetime] NULL,
	[priority] [int] NULL,
	[ReferenceNo] [varchar](128) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RMF2_WorkOrderDtls]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RMF2_WorkOrderDtls](
	[OrderID] [varchar](128) NULL,
	[ComponentID] [varchar](128) NULL,
	[Lot] [varchar](128) NULL,
	[Status] [varchar](8) NULL,
	[Qty] [numeric](18, 5) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TestInput]    Script Date: 13/5/2024 1:26:51 pm ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TestInput](
	[SerialNo] [varchar](128) NOT NULL,
	[Plant] [varchar](64) NULL,
	[Qty] [numeric](10, 5) NULL,
	[EntryDate] [datetime] NULL,
 CONSTRAINT [PK_TestInput] PRIMARY KEY CLUSTERED 
(
	[SerialNo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'LM4029', N'LM4029D', 1, N'LeMon 4029 500 sheet paper drawer')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'LM4029', N'LM4029MC', 1, N'Memory Chip')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'LM4029', N'LM4029PH', 1, N'LeMon 4029 Printer Head')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'LM4029', N'LM4029PS', 1, N'LeMon 4029 Printer Power Supply')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'LM4029', N'LM4029SB', 1, N'LeMon 4029 Printer System Board')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'LM4029PS', N'LM4029ACA', 1, N'LeMon 4029 Printer AC Adapter')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'LM4029PS', N'LM4029APCD', 1, N'LeMon 4029 Printer AC Power Cord')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'MRP_BOM', N'MRP_Child1', 1, N'MRP_Child1')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'MRP_BOM', N'MRP_Child2', 1, N'MRP_Child2')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'MRP_Child1', N'MRP_Grandchild', 1, N'MRP_Grandchild')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00001', 1, N'Motherboard BTX')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00003', 1, N'Quadcore CPU 3.4 GHz')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00004', 1, N'Tower Case with Power supply')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00005', 1, N'WLAN Card')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00006', 1, N'Gigabit Network Card')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00007', 1, N'Hard Disk 3TB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00008', 1, N'Computer Monitor 24" HDMI')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00009', 1, N'Keyboard Comfort USB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00010', 1, N'Mouse USB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'C00011', 1, N'Memory DDR RAM 8GB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10001', N'L10001', 1, N'Labor Hours Production')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00002', 1, N'Motherboard MicroATX')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00003', 1, N'Quadcore CPU 3.4 GHz')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00004', 1, N'Tower Case with Power supply')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00005', 1, N'WLAN Card')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00006', 1, N'Gigabit Network Card')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00007', 1, N'Hard Disk 3TB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00008', 1, N'Computer Monitor 24" HDMI')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00009', 1, N'Keyboard Comfort USB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00010', 1, N'Mouse USB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'C00011', 1, N'Memory DDR RAM 8GB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10002', N'L10001', 1, N'Labor Hours Production')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10003', N'A00003', 1, N'J.B. Officeprint 1186')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10003', N'L10001', 1, N'Labor Hours Production')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10003', N'P10001', 1, N'PC - 8x core, DDR 32GB, 2TB HDD')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10004', N'A00004', 1, N'Rainbow Color Printer 5.0')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10004', N'L10001', 1, N'Labor Hours Production')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P10004', N'P10002', 1, N'PC - 12x core, 64GB, 5 x 150GB SSD')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P20001', N'C00001', 1, N'Motherboard BTX')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P20001', N'C00007', 1, N'Hard Disk 3TB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P20001', N'C00011', 1, N'Memory DDR RAM 8GB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P20002', N'C00001', 1, N'Motherboard BTX')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P20002', N'C00007', 1, N'Hard Disk 3TB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'P20002', N'C00011', 1, N'Memory DDR RAM 8GB')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'S10000', N'A00001', 1, N'J.B. Officeprint 1420')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'S10000', N'L10001', 1, N'Labor Hours Production')
GO
INSERT [dbo].[RMF2_BillOfMaterials] ([ParentSKU_ID], [ComponentSKU], [ConversionRatio], [description]) VALUES (N'S10000', N'P10001', 1, N'PC - 8x core, DDR 32GB, 2TB HDD')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'76748f6e-e691-46db-b8a2-13404ee3c843', N'L10001', N'Andreas Ackermann', N'L', N'www.ackermann.netinfo@ackermann.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'e70672b2-9aac-499d-87ba-1b5965aa0d1b', N'V21000', N'Sea Corp', N'S', N'www.seacorp.eu')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'cdc5b39f-c56c-4c90-a29d-20b40a4d7c9e', N'V30000', N'Blockies Corporation', N'S', N'info@blockies.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'801426ed-06e3-4926-a8a0-22f13da42989', N'V23000', N'Anthony Smith', N'S', N'info@anthony.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'e2253e96-e7ce-4038-94d4-27aa2ebe394a', N'C42000', N'Mashina Corporation', N'C', N'info@mashina.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'e88a807d-9bc8-4d4a-a361-5857ae35b552', N'C40000', N'Earthshaker Corporation', N'C', N'info@earthshaker.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'e2f5ccd0-3399-4626-a0c6-60932d2b4175', N'C99999', N'One Time Customer', N'C', NULL)
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'c57cf8e9-fa56-442e-84b2-74bb2a2af479', N'C70000', N'Aquent Systems', N'C', N'info@aquent-sys.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'90b7bd85-e05a-4ffa-bc89-8396c62831f5', N'V70000', N'SMD Technologies', N'S', N'info@SMD-tech.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'9a2ca25a-5a93-4421-9dc8-86991fecdc30', N'C60000', N'SG Electronics', N'C', N'info@sg.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'6c0789b9-a48b-4c6f-92c8-8a7087f6cfb7', N'C30000', N'Microchips', N'C', N'info@microchips.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'fe0dc4a3-5ca3-411a-9d8e-983a2fadc0c0', N'C26000', N'River Inc', N'C', N'www.riveri.co.uk')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'a646d3cf-fcc9-4292-b4db-a80e5b8a0281', N'L10002', N'Werner Richter', N'L', N'info@werner.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'f311e58d-9ab5-47e4-ac0a-b680fabdb9fe', N'V1010', N'Far East Imports', N'S', N'info@far-east.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'871bfd64-f565-48bc-b805-c126fefb895c', N'V10000', N'Acme Associates', N'S', N'info@acme.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'03a0d45e-8ff3-4cbc-94bc-c353ee457d7f', N'C25000', N'Star Company', N'C', N'www.starcompa.eu')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'e47c0e37-b58e-4d1c-b7b6-d0b4d792c7d9', N'C20000', N'Maxi-Teq', N'C', N'info@maxi-teq.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'f063f229-d367-4cfa-b5bb-d469d16d4e08', N'V22000', N'Ocean Computers', N'S', N'ww.oceancomp.co.uk')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'6eaa5364-9231-44df-8ab9-d67c9f7c4fe1', N'V50000', N'Lumarx', N'S', N'info@lumarx.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'14b10ad3-9e32-4512-a1d9-d982535ec32a', N'V20000', N'Lasercom', N'S', N'info@lasercom.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'0c88d707-7510-4835-951c-dc9fcb110ca5', N'V60000', N'CTI Computers', N'S', N'info@CTI.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'897d80f3-19b9-42f0-a909-e07937b0ef1f', N'C23900', N'Parameter Technology', N'C', N'info@parameter.sap.com')
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'cac89b51-95f0-4dfd-9078-f7a4f1928e48', N'C99998', N'Web Customer', N'C', NULL)
GO
INSERT [dbo].[RMF2_CustomerMaster] ([ID], [CustomerCode], [CustomerName], [Organization], [POC]) VALUES (N'90379b36-6ae3-49bd-a513-fca023ee54fb', N'C50000', N'ADA Technologies', N'C', N'info@ada-tech.sap.com')
GO
INSERT [dbo].[RMF2_ProcessRecipe] ([SKU], [ProcessID], [Step], [ResType], [Duration], [LotSize]) VALUES (N'P20002', N'32GB Memory Server', 1, N'R300004', CAST(240.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_ProcessRecipe] ([SKU], [ProcessID], [Step], [ResType], [Duration], [LotSize]) VALUES (N'P20002', N'32GB Memory Server', 2, N'R300005', CAST(240.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_ProcessRecipe] ([SKU], [ProcessID], [Step], [ResType], [Duration], [LotSize]) VALUES (N'P20001', N'4GB Memory Server', 1, N'R300005', CAST(240.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_ResourceMaster] ([ResID], [ResType], [ResName], [Status], [Location]) VALUES (N'EQ_R300004', N'R300004', N'Testing Machine_01', N'Open', NULL)
GO
INSERT [dbo].[RMF2_ResourceMaster] ([ResID], [ResType], [ResName], [Status], [Location]) VALUES (N'EQ_R300005', N'R300005', N'Assembly Machine_01', N'Open', NULL)
GO
INSERT [dbo].[RMF2_ResourceType] ([ResourceType], [Description]) VALUES (N'2030', N'123')
GO
INSERT [dbo].[RMF2_ResourceType] ([ResourceType], [Description]) VALUES (N'R300004', N'Testing Machine')
GO
INSERT [dbo].[RMF2_ResourceType] ([ResourceType], [Description]) VALUES (N'R300005', N'Assembly Machine')
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'1', CAST(N'2013-01-10T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2013-01-20T00:00:00.000' AS DateTime), CAST(N'2013-01-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'10', CAST(N'2013-03-16T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2013-03-26T00:00:00.000' AS DateTime), CAST(N'2013-03-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'100', CAST(N'2014-08-13T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-08-23T00:00:00.000' AS DateTime), CAST(N'2014-08-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'101', CAST(N'2014-08-17T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-08-27T00:00:00.000' AS DateTime), CAST(N'2014-08-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'102', CAST(N'2014-08-22T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-09-01T00:00:00.000' AS DateTime), CAST(N'2014-09-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'103', CAST(N'2014-08-26T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-09-05T00:00:00.000' AS DateTime), CAST(N'2014-09-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'104', CAST(N'2014-08-31T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-09-10T00:00:00.000' AS DateTime), CAST(N'2014-09-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'105', CAST(N'2014-09-04T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-09-14T00:00:00.000' AS DateTime), CAST(N'2014-09-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'106', CAST(N'2014-09-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-09-17T00:00:00.000' AS DateTime), CAST(N'2014-09-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'107', CAST(N'2014-09-13T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-09-23T00:00:00.000' AS DateTime), CAST(N'2014-09-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'108', CAST(N'2014-09-21T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-10-01T00:00:00.000' AS DateTime), CAST(N'2014-10-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'109', CAST(N'2014-09-27T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-10-07T00:00:00.000' AS DateTime), CAST(N'2014-10-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'11', CAST(N'2013-03-20T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2013-03-30T00:00:00.000' AS DateTime), CAST(N'2013-03-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'110', CAST(N'2014-10-05T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-10-15T00:00:00.000' AS DateTime), CAST(N'2014-10-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'111', CAST(N'2014-10-11T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-10-21T00:00:00.000' AS DateTime), CAST(N'2014-10-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'112', CAST(N'2014-10-18T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-10-28T00:00:00.000' AS DateTime), CAST(N'2014-10-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'113', CAST(N'2014-10-22T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-11-01T00:00:00.000' AS DateTime), CAST(N'2014-11-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'114', CAST(N'2014-10-27T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-11-06T00:00:00.000' AS DateTime), CAST(N'2014-11-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'115', CAST(N'2014-11-01T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-11-11T00:00:00.000' AS DateTime), CAST(N'2014-11-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'116', CAST(N'2014-11-08T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-11-18T00:00:00.000' AS DateTime), CAST(N'2014-11-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'117', CAST(N'2014-11-12T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-11-22T00:00:00.000' AS DateTime), CAST(N'2014-11-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'118', CAST(N'2014-11-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-11-27T00:00:00.000' AS DateTime), CAST(N'2014-11-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'119', CAST(N'2014-11-21T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-12-01T00:00:00.000' AS DateTime), CAST(N'2014-12-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'12', CAST(N'2013-03-25T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-04-04T00:00:00.000' AS DateTime), CAST(N'2013-04-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'120', CAST(N'2014-12-04T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-12-14T00:00:00.000' AS DateTime), CAST(N'2014-12-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'121', CAST(N'2014-12-05T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-12-15T00:00:00.000' AS DateTime), CAST(N'2014-12-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'122', CAST(N'2014-12-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-12-17T00:00:00.000' AS DateTime), CAST(N'2014-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'123', CAST(N'2014-12-09T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-12-19T00:00:00.000' AS DateTime), CAST(N'2014-12-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'124', CAST(N'2014-12-13T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-12-23T00:00:00.000' AS DateTime), CAST(N'2014-12-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'125', CAST(N'2014-12-14T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-12-24T00:00:00.000' AS DateTime), CAST(N'2014-12-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'126', CAST(N'2015-01-08T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-01-18T00:00:00.000' AS DateTime), CAST(N'2015-01-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'127', CAST(N'2015-01-13T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-01-23T00:00:00.000' AS DateTime), CAST(N'2015-01-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'128', CAST(N'2015-01-18T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-01-28T00:00:00.000' AS DateTime), CAST(N'2015-01-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'129', CAST(N'2015-01-23T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-02-02T00:00:00.000' AS DateTime), CAST(N'2015-02-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'13', CAST(N'2013-03-30T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-04-09T00:00:00.000' AS DateTime), CAST(N'2013-04-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'130', CAST(N'2015-01-28T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2015-02-07T00:00:00.000' AS DateTime), CAST(N'2015-02-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'131', CAST(N'2015-02-02T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2015-02-12T00:00:00.000' AS DateTime), CAST(N'2015-02-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'132', CAST(N'2015-02-08T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2015-02-18T00:00:00.000' AS DateTime), CAST(N'2015-02-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'133', CAST(N'2015-02-13T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2015-02-23T00:00:00.000' AS DateTime), CAST(N'2015-02-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'134', CAST(N'2015-02-18T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-02-28T00:00:00.000' AS DateTime), CAST(N'2015-02-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'135', CAST(N'2015-02-23T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-03-04T00:00:00.000' AS DateTime), CAST(N'2015-03-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'136', CAST(N'2015-02-28T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-03-09T00:00:00.000' AS DateTime), CAST(N'2015-03-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'137', CAST(N'2015-03-08T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-03-18T00:00:00.000' AS DateTime), CAST(N'2015-03-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'138', CAST(N'2015-03-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2015-03-23T00:00:00.000' AS DateTime), CAST(N'2015-03-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'139', CAST(N'2015-03-18T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2015-03-28T00:00:00.000' AS DateTime), CAST(N'2015-03-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'14', CAST(N'2013-04-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2013-04-12T00:00:00.000' AS DateTime), CAST(N'2013-04-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'140', CAST(N'2015-03-23T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2015-04-02T00:00:00.000' AS DateTime), CAST(N'2015-04-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'141', CAST(N'2015-03-28T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2015-04-07T00:00:00.000' AS DateTime), CAST(N'2015-04-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'142', CAST(N'2015-04-02T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-04-12T00:00:00.000' AS DateTime), CAST(N'2015-04-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'143', CAST(N'2015-04-08T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-04-18T00:00:00.000' AS DateTime), CAST(N'2015-04-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'144', CAST(N'2015-04-18T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-04-28T00:00:00.000' AS DateTime), CAST(N'2015-04-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'145', CAST(N'2015-04-28T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-05-08T00:00:00.000' AS DateTime), CAST(N'2015-05-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'146', CAST(N'2015-05-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2015-05-23T00:00:00.000' AS DateTime), CAST(N'2015-05-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'147', CAST(N'2015-05-18T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2015-05-28T00:00:00.000' AS DateTime), CAST(N'2015-05-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'148', CAST(N'2015-05-23T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2015-06-02T00:00:00.000' AS DateTime), CAST(N'2015-06-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'149', CAST(N'2015-06-02T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2015-06-12T00:00:00.000' AS DateTime), CAST(N'2015-06-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'15', CAST(N'2013-04-05T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2013-04-15T00:00:00.000' AS DateTime), CAST(N'2013-04-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'150', CAST(N'2015-06-08T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-06-18T00:00:00.000' AS DateTime), CAST(N'2015-06-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'151', CAST(N'2015-06-13T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-06-23T00:00:00.000' AS DateTime), CAST(N'2015-06-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'152', CAST(N'2015-06-23T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-07-03T00:00:00.000' AS DateTime), CAST(N'2015-07-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'153', CAST(N'2015-06-28T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-07-08T00:00:00.000' AS DateTime), CAST(N'2015-07-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'154', CAST(N'2015-07-05T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2015-07-15T00:00:00.000' AS DateTime), CAST(N'2015-07-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'155', CAST(N'2015-07-09T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2015-07-19T00:00:00.000' AS DateTime), CAST(N'2015-07-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'156', CAST(N'2015-07-15T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2015-07-25T00:00:00.000' AS DateTime), CAST(N'2015-07-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'157', CAST(N'2015-07-21T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2015-07-31T00:00:00.000' AS DateTime), CAST(N'2015-07-31T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'158', CAST(N'2015-07-30T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-08-09T00:00:00.000' AS DateTime), CAST(N'2015-08-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'159', CAST(N'2015-08-06T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-08-16T00:00:00.000' AS DateTime), CAST(N'2015-08-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'16', CAST(N'2013-04-10T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2013-04-20T00:00:00.000' AS DateTime), CAST(N'2013-04-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'160', CAST(N'2015-08-13T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-08-23T00:00:00.000' AS DateTime), CAST(N'2015-08-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'161', CAST(N'2015-08-17T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-08-27T00:00:00.000' AS DateTime), CAST(N'2015-08-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'162', CAST(N'2015-08-22T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2015-09-01T00:00:00.000' AS DateTime), CAST(N'2015-09-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'163', CAST(N'2015-08-26T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2015-09-05T00:00:00.000' AS DateTime), CAST(N'2015-09-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'164', CAST(N'2015-08-31T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2015-09-10T00:00:00.000' AS DateTime), CAST(N'2015-09-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'165', CAST(N'2015-09-04T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2015-09-14T00:00:00.000' AS DateTime), CAST(N'2015-09-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'166', CAST(N'2015-09-07T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-09-17T00:00:00.000' AS DateTime), CAST(N'2015-09-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'167', CAST(N'2015-09-13T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-09-23T00:00:00.000' AS DateTime), CAST(N'2015-09-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'168', CAST(N'2015-09-21T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-10-01T00:00:00.000' AS DateTime), CAST(N'2015-10-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'169', CAST(N'2015-09-27T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-10-07T00:00:00.000' AS DateTime), CAST(N'2015-10-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'17', CAST(N'2013-04-20T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2013-04-30T00:00:00.000' AS DateTime), CAST(N'2013-04-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'170', CAST(N'2015-10-05T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2015-10-15T00:00:00.000' AS DateTime), CAST(N'2015-10-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'171', CAST(N'2015-10-11T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2015-10-21T00:00:00.000' AS DateTime), CAST(N'2015-10-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'172', CAST(N'2015-10-18T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2015-10-28T00:00:00.000' AS DateTime), CAST(N'2015-10-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'173', CAST(N'2015-10-22T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2015-11-01T00:00:00.000' AS DateTime), CAST(N'2015-11-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'174', CAST(N'2015-10-27T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-11-06T00:00:00.000' AS DateTime), CAST(N'2015-11-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'175', CAST(N'2015-11-01T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-11-11T00:00:00.000' AS DateTime), CAST(N'2015-11-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'176', CAST(N'2015-11-08T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-11-18T00:00:00.000' AS DateTime), CAST(N'2015-11-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'177', CAST(N'2015-11-12T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-11-22T00:00:00.000' AS DateTime), CAST(N'2015-11-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'178', CAST(N'2015-11-17T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2015-11-27T00:00:00.000' AS DateTime), CAST(N'2015-11-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'179', CAST(N'2015-11-21T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2015-12-01T00:00:00.000' AS DateTime), CAST(N'2015-12-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'18', CAST(N'2013-04-30T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-05-10T00:00:00.000' AS DateTime), CAST(N'2013-05-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'180', CAST(N'2015-12-04T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2015-12-14T00:00:00.000' AS DateTime), CAST(N'2015-12-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'181', CAST(N'2015-12-05T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2015-12-15T00:00:00.000' AS DateTime), CAST(N'2015-12-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'182', CAST(N'2015-12-07T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2015-12-17T00:00:00.000' AS DateTime), CAST(N'2015-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'183', CAST(N'2015-12-09T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2015-12-19T00:00:00.000' AS DateTime), CAST(N'2015-12-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'184', CAST(N'2015-12-13T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2015-12-23T00:00:00.000' AS DateTime), CAST(N'2015-12-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'185', CAST(N'2015-12-14T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2015-12-24T00:00:00.000' AS DateTime), CAST(N'2015-12-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'186', CAST(N'2016-01-08T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-01-18T00:00:00.000' AS DateTime), CAST(N'2016-01-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'187', CAST(N'2016-01-13T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2016-01-23T00:00:00.000' AS DateTime), CAST(N'2016-01-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'188', CAST(N'2016-01-18T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2016-01-28T00:00:00.000' AS DateTime), CAST(N'2016-01-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'189', CAST(N'2016-01-23T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-02-02T00:00:00.000' AS DateTime), CAST(N'2016-02-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'19', CAST(N'2013-05-15T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2013-05-25T00:00:00.000' AS DateTime), CAST(N'2013-05-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'190', CAST(N'2016-01-28T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-02-07T00:00:00.000' AS DateTime), CAST(N'2016-02-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'191', CAST(N'2016-02-02T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-02-12T00:00:00.000' AS DateTime), CAST(N'2016-02-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'192', CAST(N'2016-02-08T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2016-02-18T00:00:00.000' AS DateTime), CAST(N'2016-02-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'193', CAST(N'2016-02-13T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2016-02-23T00:00:00.000' AS DateTime), CAST(N'2016-02-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'194', CAST(N'2016-02-18T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-02-28T00:00:00.000' AS DateTime), CAST(N'2016-02-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'195', CAST(N'2016-02-23T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2016-03-05T00:00:00.000' AS DateTime), CAST(N'2016-03-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'196', CAST(N'2016-02-28T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2016-03-10T00:00:00.000' AS DateTime), CAST(N'2016-03-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'197', CAST(N'2016-03-08T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-03-18T00:00:00.000' AS DateTime), CAST(N'2016-03-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'198', CAST(N'2016-03-13T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-03-23T00:00:00.000' AS DateTime), CAST(N'2016-03-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'199', CAST(N'2016-03-18T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-03-28T00:00:00.000' AS DateTime), CAST(N'2016-03-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'2', CAST(N'2013-01-15T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-01-25T00:00:00.000' AS DateTime), CAST(N'2013-01-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'20', CAST(N'2013-05-20T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2013-05-30T00:00:00.000' AS DateTime), CAST(N'2013-05-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'200', CAST(N'2016-03-23T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2016-04-02T00:00:00.000' AS DateTime), CAST(N'2016-04-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'201', CAST(N'2016-03-28T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2016-04-07T00:00:00.000' AS DateTime), CAST(N'2016-04-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'202', CAST(N'2016-04-02T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-04-12T00:00:00.000' AS DateTime), CAST(N'2016-04-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'203', CAST(N'2016-04-08T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2016-04-18T00:00:00.000' AS DateTime), CAST(N'2016-04-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'204', CAST(N'2016-04-18T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2016-04-28T00:00:00.000' AS DateTime), CAST(N'2016-04-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'205', CAST(N'2016-04-28T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-05-08T00:00:00.000' AS DateTime), CAST(N'2016-05-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'206', CAST(N'2016-05-13T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-05-23T00:00:00.000' AS DateTime), CAST(N'2016-05-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'207', CAST(N'2016-05-18T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-05-28T00:00:00.000' AS DateTime), CAST(N'2016-05-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'208', CAST(N'2016-05-23T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2016-06-02T00:00:00.000' AS DateTime), CAST(N'2016-06-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'209', CAST(N'2016-06-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2016-06-12T00:00:00.000' AS DateTime), CAST(N'2016-06-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'21', CAST(N'2013-05-25T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-06-04T00:00:00.000' AS DateTime), CAST(N'2013-06-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'210', CAST(N'2016-06-08T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-06-18T00:00:00.000' AS DateTime), CAST(N'2016-06-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'211', CAST(N'2016-06-13T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2016-06-23T00:00:00.000' AS DateTime), CAST(N'2016-06-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'212', CAST(N'2016-06-23T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2016-07-03T00:00:00.000' AS DateTime), CAST(N'2016-07-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'213', CAST(N'2016-06-28T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-07-08T00:00:00.000' AS DateTime), CAST(N'2016-07-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'214', CAST(N'2016-07-05T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-07-15T00:00:00.000' AS DateTime), CAST(N'2016-07-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'215', CAST(N'2016-07-09T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-07-19T00:00:00.000' AS DateTime), CAST(N'2016-07-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'216', CAST(N'2016-07-15T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2016-07-25T00:00:00.000' AS DateTime), CAST(N'2016-07-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'217', CAST(N'2016-07-21T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2016-07-31T00:00:00.000' AS DateTime), CAST(N'2016-07-31T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'218', CAST(N'2016-07-30T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-08-09T00:00:00.000' AS DateTime), CAST(N'2016-08-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'219', CAST(N'2016-08-06T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2016-08-16T00:00:00.000' AS DateTime), CAST(N'2016-08-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'22', CAST(N'2013-06-01T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2013-06-11T00:00:00.000' AS DateTime), CAST(N'2013-06-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'220', CAST(N'2016-08-13T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2016-08-23T00:00:00.000' AS DateTime), CAST(N'2016-08-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'221', CAST(N'2016-08-17T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-08-27T00:00:00.000' AS DateTime), CAST(N'2016-08-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'222', CAST(N'2016-08-22T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-09-01T00:00:00.000' AS DateTime), CAST(N'2016-09-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'223', CAST(N'2016-08-26T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-09-05T00:00:00.000' AS DateTime), CAST(N'2016-09-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'224', CAST(N'2016-08-31T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2016-09-10T00:00:00.000' AS DateTime), CAST(N'2016-09-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'225', CAST(N'2016-09-04T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2016-09-14T00:00:00.000' AS DateTime), CAST(N'2016-09-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'226', CAST(N'2016-09-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-09-17T00:00:00.000' AS DateTime), CAST(N'2016-09-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'227', CAST(N'2016-09-13T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2016-09-23T00:00:00.000' AS DateTime), CAST(N'2016-09-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'228', CAST(N'2016-09-21T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2016-10-01T00:00:00.000' AS DateTime), CAST(N'2016-10-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'229', CAST(N'2016-09-27T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-10-07T00:00:00.000' AS DateTime), CAST(N'2016-10-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'23', CAST(N'2013-06-10T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2013-06-20T00:00:00.000' AS DateTime), CAST(N'2013-06-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'230', CAST(N'2016-10-05T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-10-15T00:00:00.000' AS DateTime), CAST(N'2016-10-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'231', CAST(N'2016-10-11T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-10-21T00:00:00.000' AS DateTime), CAST(N'2016-10-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'232', CAST(N'2016-10-18T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2016-10-28T00:00:00.000' AS DateTime), CAST(N'2016-10-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'233', CAST(N'2016-10-22T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2016-11-01T00:00:00.000' AS DateTime), CAST(N'2016-11-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'234', CAST(N'2016-10-27T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-11-06T00:00:00.000' AS DateTime), CAST(N'2016-11-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'235', CAST(N'2016-11-01T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2016-11-11T00:00:00.000' AS DateTime), CAST(N'2016-11-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'236', CAST(N'2016-11-08T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2016-11-18T00:00:00.000' AS DateTime), CAST(N'2016-11-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'237', CAST(N'2016-11-12T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-11-22T00:00:00.000' AS DateTime), CAST(N'2016-11-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'238', CAST(N'2016-11-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-11-27T00:00:00.000' AS DateTime), CAST(N'2016-11-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'239', CAST(N'2016-11-21T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-12-01T00:00:00.000' AS DateTime), CAST(N'2016-12-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'24', CAST(N'2013-06-15T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2013-06-25T00:00:00.000' AS DateTime), CAST(N'2013-06-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'240', CAST(N'2016-12-04T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2016-12-14T00:00:00.000' AS DateTime), CAST(N'2016-12-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'241', CAST(N'2016-12-05T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2016-12-15T00:00:00.000' AS DateTime), CAST(N'2016-12-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'242', CAST(N'2016-12-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2016-12-17T00:00:00.000' AS DateTime), CAST(N'2016-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'243', CAST(N'2016-12-09T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2016-12-19T00:00:00.000' AS DateTime), CAST(N'2016-12-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'244', CAST(N'2016-12-13T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2016-12-23T00:00:00.000' AS DateTime), CAST(N'2016-12-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'245', CAST(N'2016-12-14T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2016-12-24T00:00:00.000' AS DateTime), CAST(N'2016-12-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'246', CAST(N'2017-06-07T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2017-07-07T00:00:00.000' AS DateTime), CAST(N'2017-07-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'247', CAST(N'2017-03-07T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2017-04-06T00:00:00.000' AS DateTime), CAST(N'2017-04-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'248', CAST(N'2017-04-29T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2017-05-29T00:00:00.000' AS DateTime), CAST(N'2017-05-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'249', CAST(N'2017-04-27T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2017-05-27T00:00:00.000' AS DateTime), CAST(N'2017-05-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'25', CAST(N'2013-06-25T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-07-05T00:00:00.000' AS DateTime), CAST(N'2013-07-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'250', CAST(N'2017-02-10T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2017-03-12T00:00:00.000' AS DateTime), CAST(N'2017-03-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'251', CAST(N'2017-03-25T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2017-04-24T00:00:00.000' AS DateTime), CAST(N'2017-04-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'252', CAST(N'2017-01-19T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2017-02-18T00:00:00.000' AS DateTime), CAST(N'2017-02-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'253', CAST(N'2017-04-25T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2017-05-25T00:00:00.000' AS DateTime), CAST(N'2017-05-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'254', CAST(N'2017-04-17T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2017-05-17T00:00:00.000' AS DateTime), CAST(N'2017-05-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'255', CAST(N'2017-05-16T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2017-06-15T00:00:00.000' AS DateTime), CAST(N'2017-06-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'256', CAST(N'2017-04-01T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2017-05-01T00:00:00.000' AS DateTime), CAST(N'2017-05-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'257', CAST(N'2017-03-31T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2017-04-30T00:00:00.000' AS DateTime), CAST(N'2017-04-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'258', CAST(N'2017-06-06T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2017-07-06T00:00:00.000' AS DateTime), CAST(N'2017-07-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'259', CAST(N'2017-04-15T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2017-05-15T00:00:00.000' AS DateTime), CAST(N'2017-05-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'26', CAST(N'2013-06-30T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2013-07-10T00:00:00.000' AS DateTime), CAST(N'2013-07-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'260', CAST(N'2017-03-23T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2017-04-22T00:00:00.000' AS DateTime), CAST(N'2017-04-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'261', CAST(N'2017-06-09T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2017-07-09T00:00:00.000' AS DateTime), CAST(N'2017-07-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'262', CAST(N'2017-02-22T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2017-03-24T00:00:00.000' AS DateTime), CAST(N'2017-03-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'263', CAST(N'2017-10-29T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2017-11-28T00:00:00.000' AS DateTime), CAST(N'2017-11-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'264', CAST(N'2017-09-02T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2017-10-02T00:00:00.000' AS DateTime), CAST(N'2017-10-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'265', CAST(N'2017-10-30T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2017-11-29T00:00:00.000' AS DateTime), CAST(N'2017-11-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'266', CAST(N'2017-12-24T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2018-01-23T00:00:00.000' AS DateTime), CAST(N'2018-01-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'267', CAST(N'2017-11-02T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2017-12-02T00:00:00.000' AS DateTime), CAST(N'2017-12-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'268', CAST(N'2017-10-22T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2017-11-21T00:00:00.000' AS DateTime), CAST(N'2017-11-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'269', CAST(N'2017-08-11T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2017-09-10T00:00:00.000' AS DateTime), CAST(N'2017-09-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'27', CAST(N'2013-07-07T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2013-07-20T00:00:00.000' AS DateTime), CAST(N'2013-07-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'270', CAST(N'2017-08-22T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2017-09-21T00:00:00.000' AS DateTime), CAST(N'2017-09-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'271', CAST(N'2017-09-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2017-10-17T00:00:00.000' AS DateTime), CAST(N'2017-10-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'272', CAST(N'2017-11-03T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2017-12-03T00:00:00.000' AS DateTime), CAST(N'2017-12-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'273', CAST(N'2017-11-08T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2017-12-08T00:00:00.000' AS DateTime), CAST(N'2017-12-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'274', CAST(N'2017-09-30T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2017-10-30T00:00:00.000' AS DateTime), CAST(N'2017-10-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'275', CAST(N'2017-08-15T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2017-09-14T00:00:00.000' AS DateTime), CAST(N'2017-09-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'276', CAST(N'2017-08-19T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2017-09-18T00:00:00.000' AS DateTime), CAST(N'2017-09-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'277', CAST(N'2017-10-21T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2017-11-20T00:00:00.000' AS DateTime), CAST(N'2017-11-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'278', CAST(N'2017-12-18T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2018-01-17T00:00:00.000' AS DateTime), CAST(N'2018-01-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'279', CAST(N'2017-12-23T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2018-01-22T00:00:00.000' AS DateTime), CAST(N'2018-01-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'28', CAST(N'2013-07-11T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-07-20T00:00:00.000' AS DateTime), CAST(N'2013-07-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'280', CAST(N'2017-09-02T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2017-10-02T00:00:00.000' AS DateTime), CAST(N'2017-10-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'281', CAST(N'2017-12-25T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2018-01-24T00:00:00.000' AS DateTime), CAST(N'2018-01-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'282', CAST(N'2018-02-25T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2018-03-27T00:00:00.000' AS DateTime), CAST(N'2018-03-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'283', CAST(N'2018-04-16T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2018-05-16T00:00:00.000' AS DateTime), CAST(N'2018-05-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'284', CAST(N'2018-05-09T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2018-06-08T00:00:00.000' AS DateTime), CAST(N'2018-06-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'285', CAST(N'2018-03-02T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2018-04-01T00:00:00.000' AS DateTime), CAST(N'2018-04-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'286', CAST(N'2018-02-07T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2018-03-09T00:00:00.000' AS DateTime), CAST(N'2018-03-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'287', CAST(N'2018-04-01T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2018-05-01T00:00:00.000' AS DateTime), CAST(N'2018-05-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'288', CAST(N'2018-04-10T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2018-05-10T00:00:00.000' AS DateTime), CAST(N'2018-05-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'289', CAST(N'2018-03-16T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2018-04-15T00:00:00.000' AS DateTime), CAST(N'2018-04-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'29', CAST(N'2013-07-18T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2013-07-28T00:00:00.000' AS DateTime), CAST(N'2013-07-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'290', CAST(N'2018-04-20T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2018-05-20T00:00:00.000' AS DateTime), CAST(N'2018-05-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'291', CAST(N'2018-01-11T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2018-02-10T00:00:00.000' AS DateTime), CAST(N'2018-02-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'292', CAST(N'2018-04-05T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2018-05-05T00:00:00.000' AS DateTime), CAST(N'2018-05-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'293', CAST(N'2018-05-29T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2018-06-28T00:00:00.000' AS DateTime), CAST(N'2018-06-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'294', CAST(N'2018-01-30T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2018-03-01T00:00:00.000' AS DateTime), CAST(N'2018-03-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'295', CAST(N'2018-05-23T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2018-06-22T00:00:00.000' AS DateTime), CAST(N'2018-06-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'296', CAST(N'2018-03-20T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2018-04-19T00:00:00.000' AS DateTime), CAST(N'2018-04-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'297', CAST(N'2018-02-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2018-03-15T00:00:00.000' AS DateTime), CAST(N'2018-03-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'298', CAST(N'2018-01-02T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2018-02-01T00:00:00.000' AS DateTime), CAST(N'2018-02-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'299', CAST(N'2018-01-22T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2018-02-21T00:00:00.000' AS DateTime), CAST(N'2018-02-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'3', CAST(N'2013-01-20T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2013-01-30T00:00:00.000' AS DateTime), CAST(N'2013-01-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'30', CAST(N'2013-07-23T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2013-07-31T00:00:00.000' AS DateTime), CAST(N'2013-07-31T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'300', CAST(N'2018-04-24T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2018-05-24T00:00:00.000' AS DateTime), CAST(N'2018-05-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'301', CAST(N'2018-07-19T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2018-08-18T00:00:00.000' AS DateTime), CAST(N'2018-08-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'302', CAST(N'2018-09-25T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2018-10-25T00:00:00.000' AS DateTime), CAST(N'2018-10-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'303', CAST(N'2018-08-03T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2018-09-02T00:00:00.000' AS DateTime), CAST(N'2018-09-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'304', CAST(N'2018-11-12T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2018-12-12T00:00:00.000' AS DateTime), CAST(N'2018-12-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'305', CAST(N'2018-11-17T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2018-12-17T00:00:00.000' AS DateTime), CAST(N'2018-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'306', CAST(N'2018-11-03T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2018-12-03T00:00:00.000' AS DateTime), CAST(N'2018-12-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'307', CAST(N'2018-12-15T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-01-14T00:00:00.000' AS DateTime), CAST(N'2019-01-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'308', CAST(N'2018-11-28T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2018-12-28T00:00:00.000' AS DateTime), CAST(N'2018-12-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'309', CAST(N'2018-07-05T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2018-08-04T00:00:00.000' AS DateTime), CAST(N'2018-08-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'31', CAST(N'2013-08-01T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2013-08-10T00:00:00.000' AS DateTime), CAST(N'2013-08-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'310', CAST(N'2018-11-06T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2018-12-06T00:00:00.000' AS DateTime), CAST(N'2018-12-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'311', CAST(N'2018-07-23T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2018-08-22T00:00:00.000' AS DateTime), CAST(N'2018-08-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'312', CAST(N'2018-10-27T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2018-11-26T00:00:00.000' AS DateTime), CAST(N'2018-11-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'313', CAST(N'2018-12-12T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2019-01-11T00:00:00.000' AS DateTime), CAST(N'2019-01-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'314', CAST(N'2018-08-08T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2018-09-07T00:00:00.000' AS DateTime), CAST(N'2018-09-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'315', CAST(N'2018-09-03T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2018-10-03T00:00:00.000' AS DateTime), CAST(N'2018-10-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'316', CAST(N'2019-05-19T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-06-18T00:00:00.000' AS DateTime), CAST(N'2019-06-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'317', CAST(N'2019-04-18T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2019-05-18T00:00:00.000' AS DateTime), CAST(N'2019-05-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'318', CAST(N'2019-01-27T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2019-02-26T00:00:00.000' AS DateTime), CAST(N'2019-02-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'319', CAST(N'2019-01-21T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2019-02-20T00:00:00.000' AS DateTime), CAST(N'2019-02-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'32', CAST(N'2013-08-08T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2013-08-17T00:00:00.000' AS DateTime), CAST(N'2013-08-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'320', CAST(N'2019-01-12T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2019-02-11T00:00:00.000' AS DateTime), CAST(N'2019-02-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'321', CAST(N'2019-06-30T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2019-07-30T00:00:00.000' AS DateTime), CAST(N'2019-07-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'322', CAST(N'2019-03-22T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2019-04-21T00:00:00.000' AS DateTime), CAST(N'2019-04-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'323', CAST(N'2019-02-12T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2019-03-13T00:00:00.000' AS DateTime), CAST(N'2019-03-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'324', CAST(N'2019-04-22T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-05-22T00:00:00.000' AS DateTime), CAST(N'2019-05-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'325', CAST(N'2019-01-19T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2019-02-18T00:00:00.000' AS DateTime), CAST(N'2019-02-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'326', CAST(N'2019-02-10T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2019-03-11T00:00:00.000' AS DateTime), CAST(N'2019-03-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'327', CAST(N'2019-04-06T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2019-05-06T00:00:00.000' AS DateTime), CAST(N'2019-05-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'328', CAST(N'2019-01-15T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2019-02-14T00:00:00.000' AS DateTime), CAST(N'2019-02-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'329', CAST(N'2019-01-20T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2019-02-19T00:00:00.000' AS DateTime), CAST(N'2019-02-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'33', CAST(N'2013-08-14T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2013-08-23T00:00:00.000' AS DateTime), CAST(N'2013-08-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'330', CAST(N'2019-04-30T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2019-05-30T00:00:00.000' AS DateTime), CAST(N'2019-05-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'331', CAST(N'2019-05-23T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2019-06-22T00:00:00.000' AS DateTime), CAST(N'2019-06-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'332', CAST(N'2019-06-11T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-07-11T00:00:00.000' AS DateTime), CAST(N'2019-07-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'333', CAST(N'2019-04-30T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2019-05-30T00:00:00.000' AS DateTime), CAST(N'2019-05-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'334', CAST(N'2019-10-23T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2019-11-22T00:00:00.000' AS DateTime), CAST(N'2019-11-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'335', CAST(N'2019-08-20T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-09-19T00:00:00.000' AS DateTime), CAST(N'2019-09-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'336', CAST(N'2019-10-06T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2019-11-05T00:00:00.000' AS DateTime), CAST(N'2019-11-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'337', CAST(N'2019-11-22T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2019-12-22T00:00:00.000' AS DateTime), CAST(N'2019-12-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'338', CAST(N'2019-09-29T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2019-10-29T00:00:00.000' AS DateTime), CAST(N'2019-10-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'339', CAST(N'2019-12-23T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-01-22T00:00:00.000' AS DateTime), CAST(N'2020-01-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'34', CAST(N'2013-08-20T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-08-30T00:00:00.000' AS DateTime), CAST(N'2013-08-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'340', CAST(N'2019-10-28T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2019-11-27T00:00:00.000' AS DateTime), CAST(N'2019-11-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'341', CAST(N'2019-07-26T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2019-08-25T00:00:00.000' AS DateTime), CAST(N'2019-08-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'342', CAST(N'2019-10-14T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2019-11-13T00:00:00.000' AS DateTime), CAST(N'2019-11-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'343', CAST(N'2019-07-26T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-08-25T00:00:00.000' AS DateTime), CAST(N'2019-08-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'344', CAST(N'2019-12-08T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-01-07T00:00:00.000' AS DateTime), CAST(N'2020-01-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'345', CAST(N'2019-07-30T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2019-08-29T00:00:00.000' AS DateTime), CAST(N'2019-08-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'346', CAST(N'2019-08-12T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-09-11T00:00:00.000' AS DateTime), CAST(N'2019-09-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'347', CAST(N'2019-10-27T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2019-11-26T00:00:00.000' AS DateTime), CAST(N'2019-11-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'348', CAST(N'2019-07-11T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2019-08-10T00:00:00.000' AS DateTime), CAST(N'2019-08-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'349', CAST(N'2019-08-07T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2019-09-06T00:00:00.000' AS DateTime), CAST(N'2019-09-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'35', CAST(N'2013-08-25T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2013-09-05T00:00:00.000' AS DateTime), CAST(N'2013-09-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'350', CAST(N'2019-09-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2019-10-02T00:00:00.000' AS DateTime), CAST(N'2019-10-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'351', CAST(N'2019-12-10T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-01-09T00:00:00.000' AS DateTime), CAST(N'2020-01-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'352', CAST(N'2020-02-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-03-15T00:00:00.000' AS DateTime), CAST(N'2020-03-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'353', CAST(N'2020-03-03T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-04-02T00:00:00.000' AS DateTime), CAST(N'2020-04-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'354', CAST(N'2020-01-08T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-02-07T00:00:00.000' AS DateTime), CAST(N'2020-02-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'355', CAST(N'2020-01-29T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-02-28T00:00:00.000' AS DateTime), CAST(N'2020-02-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'356', CAST(N'2020-03-01T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-03-31T00:00:00.000' AS DateTime), CAST(N'2020-03-31T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'357', CAST(N'2020-03-08T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-03-08T00:00:00.000' AS DateTime), CAST(N'2020-03-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'358', CAST(N'2020-03-08T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-04-01T00:00:00.000' AS DateTime), CAST(N'2020-04-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'359', CAST(N'2020-03-08T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-03-08T00:00:00.000' AS DateTime), CAST(N'2020-03-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'36', CAST(N'2013-08-28T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-09-06T00:00:00.000' AS DateTime), CAST(N'2013-09-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'360', CAST(N'2020-03-08T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-03-08T00:00:00.000' AS DateTime), CAST(N'2020-03-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'361', CAST(N'2020-03-08T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-03-08T00:00:00.000' AS DateTime), CAST(N'2020-03-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'362', CAST(N'2020-03-08T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-03-08T00:00:00.000' AS DateTime), CAST(N'2020-03-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'363', CAST(N'2020-03-09T00:00:00.000' AS DateTime), N'L10001', N'Open', CAST(N'2020-04-08T00:00:00.000' AS DateTime), CAST(N'2020-04-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'364', CAST(N'2020-03-27T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-04-26T00:00:00.000' AS DateTime), CAST(N'2020-04-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'365', CAST(N'2020-03-09T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-04-08T00:00:00.000' AS DateTime), CAST(N'2020-04-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'366', CAST(N'2020-03-13T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-04-12T00:00:00.000' AS DateTime), CAST(N'2020-04-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'367', CAST(N'2020-03-12T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-04-11T00:00:00.000' AS DateTime), CAST(N'2020-04-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'368', CAST(N'2020-03-27T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-04-26T00:00:00.000' AS DateTime), CAST(N'2020-04-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'369', CAST(N'2020-03-26T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-04-25T00:00:00.000' AS DateTime), CAST(N'2020-04-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'37', CAST(N'2013-09-02T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2013-09-12T00:00:00.000' AS DateTime), CAST(N'2013-09-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'370', CAST(N'2020-03-14T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-04-13T00:00:00.000' AS DateTime), CAST(N'2020-04-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'371', CAST(N'2020-03-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-04-12T00:00:00.000' AS DateTime), CAST(N'2020-04-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'372', CAST(N'2020-03-30T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-04-29T00:00:00.000' AS DateTime), CAST(N'2020-04-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'373', CAST(N'2020-03-30T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-04-29T00:00:00.000' AS DateTime), CAST(N'2020-04-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'374', CAST(N'2020-03-13T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-04-12T00:00:00.000' AS DateTime), CAST(N'2020-04-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'375', CAST(N'2020-03-13T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-04-12T00:00:00.000' AS DateTime), CAST(N'2020-04-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'376', CAST(N'2020-03-15T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-04-14T00:00:00.000' AS DateTime), CAST(N'2020-04-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'377', CAST(N'2020-03-16T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-04-15T00:00:00.000' AS DateTime), CAST(N'2020-04-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'378', CAST(N'2020-03-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-04-16T00:00:00.000' AS DateTime), CAST(N'2020-04-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'379', CAST(N'2020-03-04T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-04-03T00:00:00.000' AS DateTime), CAST(N'2020-04-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'38', CAST(N'2013-09-06T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2013-09-15T00:00:00.000' AS DateTime), CAST(N'2013-09-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'380', CAST(N'2020-03-28T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-04-27T00:00:00.000' AS DateTime), CAST(N'2020-04-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'381', CAST(N'2020-03-25T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-04-24T00:00:00.000' AS DateTime), CAST(N'2020-04-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'382', CAST(N'2020-03-05T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-04-04T00:00:00.000' AS DateTime), CAST(N'2020-04-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'383', CAST(N'2020-03-10T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-04-09T00:00:00.000' AS DateTime), CAST(N'2020-04-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'384', CAST(N'2020-03-21T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-04-20T00:00:00.000' AS DateTime), CAST(N'2020-04-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'385', CAST(N'2020-03-09T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-04-08T00:00:00.000' AS DateTime), CAST(N'2020-04-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'386', CAST(N'2020-03-18T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-04-17T00:00:00.000' AS DateTime), CAST(N'2020-04-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'387', CAST(N'2020-03-21T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-04-20T00:00:00.000' AS DateTime), CAST(N'2020-04-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'388', CAST(N'2020-03-16T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-04-15T00:00:00.000' AS DateTime), CAST(N'2020-04-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'389', CAST(N'2020-04-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-05-02T00:00:00.000' AS DateTime), CAST(N'2020-05-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'39', CAST(N'2013-09-09T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-09-20T00:00:00.000' AS DateTime), CAST(N'2013-09-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'390', CAST(N'2020-04-03T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2020-05-03T00:00:00.000' AS DateTime), CAST(N'2020-05-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'391', CAST(N'2020-04-15T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-05-15T00:00:00.000' AS DateTime), CAST(N'2020-05-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'392', CAST(N'2020-04-29T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-05-29T00:00:00.000' AS DateTime), CAST(N'2020-05-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'393', CAST(N'2020-04-26T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-05-26T00:00:00.000' AS DateTime), CAST(N'2020-05-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'394', CAST(N'2020-04-27T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-05-27T00:00:00.000' AS DateTime), CAST(N'2020-05-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'395', CAST(N'2020-04-03T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2020-05-03T00:00:00.000' AS DateTime), CAST(N'2020-05-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'396', CAST(N'2020-04-09T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2020-05-09T00:00:00.000' AS DateTime), CAST(N'2020-05-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'397', CAST(N'2020-04-17T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-05-17T00:00:00.000' AS DateTime), CAST(N'2020-05-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'398', CAST(N'2020-04-05T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-05-05T00:00:00.000' AS DateTime), CAST(N'2020-05-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'399', CAST(N'2020-04-14T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-05-14T00:00:00.000' AS DateTime), CAST(N'2020-05-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'4', CAST(N'2013-01-25T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2013-02-04T00:00:00.000' AS DateTime), CAST(N'2013-02-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'40', CAST(N'2013-09-15T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2013-09-25T00:00:00.000' AS DateTime), CAST(N'2013-09-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'400', CAST(N'2020-04-24T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-05-24T00:00:00.000' AS DateTime), CAST(N'2020-05-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'401', CAST(N'2020-04-11T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2020-05-11T00:00:00.000' AS DateTime), CAST(N'2020-05-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'402', CAST(N'2020-04-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-05-17T00:00:00.000' AS DateTime), CAST(N'2020-05-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'403', CAST(N'2020-05-05T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-06-04T00:00:00.000' AS DateTime), CAST(N'2020-06-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'404', CAST(N'2020-05-12T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-06-11T00:00:00.000' AS DateTime), CAST(N'2020-06-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'405', CAST(N'2020-05-12T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-06-11T00:00:00.000' AS DateTime), CAST(N'2020-06-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'406', CAST(N'2020-05-06T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-06-05T00:00:00.000' AS DateTime), CAST(N'2020-06-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'407', CAST(N'2020-05-29T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-06-28T00:00:00.000' AS DateTime), CAST(N'2020-06-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'408', CAST(N'2020-05-19T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-06-18T00:00:00.000' AS DateTime), CAST(N'2020-06-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'409', CAST(N'2020-05-08T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-06-07T00:00:00.000' AS DateTime), CAST(N'2020-06-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'41', CAST(N'2013-09-23T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-09-30T00:00:00.000' AS DateTime), CAST(N'2013-09-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'410', CAST(N'2020-05-05T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-06-04T00:00:00.000' AS DateTime), CAST(N'2020-06-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'411', CAST(N'2020-05-22T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-06-21T00:00:00.000' AS DateTime), CAST(N'2020-06-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'412', CAST(N'2020-05-20T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-06-19T00:00:00.000' AS DateTime), CAST(N'2020-06-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'413', CAST(N'2020-05-09T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-06-08T00:00:00.000' AS DateTime), CAST(N'2020-06-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'414', CAST(N'2020-05-20T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-06-19T00:00:00.000' AS DateTime), CAST(N'2020-06-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'415', CAST(N'2020-06-27T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-07-27T00:00:00.000' AS DateTime), CAST(N'2020-07-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'416', CAST(N'2020-06-09T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2020-07-09T00:00:00.000' AS DateTime), CAST(N'2020-07-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'417', CAST(N'2020-06-27T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-07-27T00:00:00.000' AS DateTime), CAST(N'2020-07-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'418', CAST(N'2020-06-06T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-07-06T00:00:00.000' AS DateTime), CAST(N'2020-07-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'419', CAST(N'2020-06-02T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-07-02T00:00:00.000' AS DateTime), CAST(N'2020-07-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'42', CAST(N'2013-09-29T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2013-10-10T00:00:00.000' AS DateTime), CAST(N'2013-10-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'420', CAST(N'2020-06-29T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-07-29T00:00:00.000' AS DateTime), CAST(N'2020-07-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'421', CAST(N'2020-06-09T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-07-09T00:00:00.000' AS DateTime), CAST(N'2020-07-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'422', CAST(N'2020-06-28T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-07-28T00:00:00.000' AS DateTime), CAST(N'2020-07-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'423', CAST(N'2020-06-11T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-07-11T00:00:00.000' AS DateTime), CAST(N'2020-07-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'424', CAST(N'2020-06-03T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-07-03T00:00:00.000' AS DateTime), CAST(N'2020-07-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'425', CAST(N'2020-06-19T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-07-19T00:00:00.000' AS DateTime), CAST(N'2020-07-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'426', CAST(N'2020-06-06T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-07-06T00:00:00.000' AS DateTime), CAST(N'2020-07-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'427', CAST(N'2020-07-05T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-08-04T00:00:00.000' AS DateTime), CAST(N'2020-08-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'428', CAST(N'2020-07-30T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2020-08-29T00:00:00.000' AS DateTime), CAST(N'2020-08-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'429', CAST(N'2020-07-10T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-08-09T00:00:00.000' AS DateTime), CAST(N'2020-08-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'43', CAST(N'2013-10-06T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2013-10-15T00:00:00.000' AS DateTime), CAST(N'2013-10-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'430', CAST(N'2020-07-24T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-08-23T00:00:00.000' AS DateTime), CAST(N'2020-08-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'431', CAST(N'2020-07-26T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2020-08-25T00:00:00.000' AS DateTime), CAST(N'2020-08-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'432', CAST(N'2020-07-05T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-08-04T00:00:00.000' AS DateTime), CAST(N'2020-08-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'433', CAST(N'2020-07-03T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-08-02T00:00:00.000' AS DateTime), CAST(N'2020-08-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'434', CAST(N'2020-07-25T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-08-24T00:00:00.000' AS DateTime), CAST(N'2020-08-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'435', CAST(N'2020-07-27T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-08-26T00:00:00.000' AS DateTime), CAST(N'2020-08-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'436', CAST(N'2020-07-28T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-08-27T00:00:00.000' AS DateTime), CAST(N'2020-08-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'437', CAST(N'2020-07-14T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-08-13T00:00:00.000' AS DateTime), CAST(N'2020-08-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'438', CAST(N'2020-07-21T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2020-08-20T00:00:00.000' AS DateTime), CAST(N'2020-08-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'439', CAST(N'2020-07-27T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-08-26T00:00:00.000' AS DateTime), CAST(N'2020-08-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'44', CAST(N'2013-10-12T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2013-10-22T00:00:00.000' AS DateTime), CAST(N'2013-10-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'440', CAST(N'2020-07-16T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-08-15T00:00:00.000' AS DateTime), CAST(N'2020-08-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'441', CAST(N'2020-08-10T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-09-09T00:00:00.000' AS DateTime), CAST(N'2020-09-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'442', CAST(N'2020-08-23T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-09-22T00:00:00.000' AS DateTime), CAST(N'2020-09-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'443', CAST(N'2020-08-13T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-09-12T00:00:00.000' AS DateTime), CAST(N'2020-09-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'444', CAST(N'2020-08-16T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-09-15T00:00:00.000' AS DateTime), CAST(N'2020-09-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'445', CAST(N'2020-08-13T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-09-12T00:00:00.000' AS DateTime), CAST(N'2020-09-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'446', CAST(N'2020-08-27T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2020-09-26T00:00:00.000' AS DateTime), CAST(N'2020-09-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'447', CAST(N'2020-08-08T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-09-07T00:00:00.000' AS DateTime), CAST(N'2020-09-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'448', CAST(N'2020-08-16T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-09-15T00:00:00.000' AS DateTime), CAST(N'2020-09-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'449', CAST(N'2020-08-11T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-09-10T00:00:00.000' AS DateTime), CAST(N'2020-09-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'45', CAST(N'2013-10-19T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-10-30T00:00:00.000' AS DateTime), CAST(N'2013-10-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'450', CAST(N'2020-08-11T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-09-10T00:00:00.000' AS DateTime), CAST(N'2020-09-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'451', CAST(N'2020-08-28T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2020-09-27T00:00:00.000' AS DateTime), CAST(N'2020-09-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'452', CAST(N'2020-08-17T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-09-16T00:00:00.000' AS DateTime), CAST(N'2020-09-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'453', CAST(N'2020-08-22T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-09-21T00:00:00.000' AS DateTime), CAST(N'2020-09-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'454', CAST(N'2020-09-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-10-13T00:00:00.000' AS DateTime), CAST(N'2020-10-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'455', CAST(N'2020-09-19T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-10-19T00:00:00.000' AS DateTime), CAST(N'2020-10-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'456', CAST(N'2020-09-19T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-10-19T00:00:00.000' AS DateTime), CAST(N'2020-10-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'457', CAST(N'2020-09-19T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2020-10-19T00:00:00.000' AS DateTime), CAST(N'2020-10-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'458', CAST(N'2020-09-22T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2020-10-22T00:00:00.000' AS DateTime), CAST(N'2020-10-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'459', CAST(N'2020-09-24T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-10-24T00:00:00.000' AS DateTime), CAST(N'2020-10-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'46', CAST(N'2013-10-23T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2013-11-01T00:00:00.000' AS DateTime), CAST(N'2013-11-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'460', CAST(N'2020-09-04T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-10-04T00:00:00.000' AS DateTime), CAST(N'2020-10-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'461', CAST(N'2020-09-18T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2020-10-18T00:00:00.000' AS DateTime), CAST(N'2020-10-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'462', CAST(N'2020-09-12T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-10-12T00:00:00.000' AS DateTime), CAST(N'2020-10-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'463', CAST(N'2020-09-18T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2020-10-18T00:00:00.000' AS DateTime), CAST(N'2020-10-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'464', CAST(N'2020-09-25T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-10-25T00:00:00.000' AS DateTime), CAST(N'2020-10-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'465', CAST(N'2020-09-09T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-10-09T00:00:00.000' AS DateTime), CAST(N'2020-10-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'466', CAST(N'2020-09-15T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2020-10-15T00:00:00.000' AS DateTime), CAST(N'2020-10-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'467', CAST(N'2020-09-21T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2020-10-21T00:00:00.000' AS DateTime), CAST(N'2020-10-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'468', CAST(N'2020-09-21T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-10-21T00:00:00.000' AS DateTime), CAST(N'2020-10-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'469', CAST(N'2020-10-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-11-06T00:00:00.000' AS DateTime), CAST(N'2020-11-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'47', CAST(N'2013-10-28T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2013-11-08T00:00:00.000' AS DateTime), CAST(N'2013-11-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'470', CAST(N'2020-10-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2020-11-01T00:00:00.000' AS DateTime), CAST(N'2020-11-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'471', CAST(N'2020-10-04T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2020-11-03T00:00:00.000' AS DateTime), CAST(N'2020-11-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'472', CAST(N'2020-10-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-11-12T00:00:00.000' AS DateTime), CAST(N'2020-11-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'473', CAST(N'2020-10-22T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-11-21T00:00:00.000' AS DateTime), CAST(N'2020-11-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'474', CAST(N'2020-10-20T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2020-11-19T00:00:00.000' AS DateTime), CAST(N'2020-11-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'475', CAST(N'2020-10-04T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2020-11-03T00:00:00.000' AS DateTime), CAST(N'2020-11-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'476', CAST(N'2020-10-28T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2020-11-27T00:00:00.000' AS DateTime), CAST(N'2020-11-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'477', CAST(N'2020-10-15T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-11-14T00:00:00.000' AS DateTime), CAST(N'2020-11-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'478', CAST(N'2020-10-17T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2020-11-16T00:00:00.000' AS DateTime), CAST(N'2020-11-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'479', CAST(N'2020-10-23T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2020-11-22T00:00:00.000' AS DateTime), CAST(N'2020-11-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'48', CAST(N'2013-10-31T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-11-10T00:00:00.000' AS DateTime), CAST(N'2013-11-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'480', CAST(N'2020-10-20T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2020-11-19T00:00:00.000' AS DateTime), CAST(N'2020-11-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'481', CAST(N'2020-10-10T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2020-11-09T00:00:00.000' AS DateTime), CAST(N'2020-11-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'482', CAST(N'2020-10-19T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2020-11-18T00:00:00.000' AS DateTime), CAST(N'2020-11-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'483', CAST(N'2020-10-18T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2020-11-17T00:00:00.000' AS DateTime), CAST(N'2020-11-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'484', CAST(N'2021-01-22T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2021-02-21T00:00:00.000' AS DateTime), CAST(N'2021-02-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'485', CAST(N'2021-01-18T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-02-17T00:00:00.000' AS DateTime), CAST(N'2021-02-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'486', CAST(N'2021-01-10T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-02-09T00:00:00.000' AS DateTime), CAST(N'2021-02-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'487', CAST(N'2021-01-02T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-02-01T00:00:00.000' AS DateTime), CAST(N'2021-02-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'488', CAST(N'2021-01-10T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-02-09T00:00:00.000' AS DateTime), CAST(N'2021-02-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'489', CAST(N'2021-01-07T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2021-02-06T00:00:00.000' AS DateTime), CAST(N'2021-02-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'49', CAST(N'2013-11-09T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2013-11-20T00:00:00.000' AS DateTime), CAST(N'2013-11-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'490', CAST(N'2021-01-17T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2021-02-16T00:00:00.000' AS DateTime), CAST(N'2021-02-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'491', CAST(N'2021-01-27T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-02-26T00:00:00.000' AS DateTime), CAST(N'2021-02-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'492', CAST(N'2021-01-27T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-02-26T00:00:00.000' AS DateTime), CAST(N'2021-02-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'493', CAST(N'2021-01-24T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-02-23T00:00:00.000' AS DateTime), CAST(N'2021-02-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'494', CAST(N'2021-01-12T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2021-02-11T00:00:00.000' AS DateTime), CAST(N'2021-02-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'495', CAST(N'2021-01-28T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-02-27T00:00:00.000' AS DateTime), CAST(N'2021-02-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'496', CAST(N'2021-01-22T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-02-21T00:00:00.000' AS DateTime), CAST(N'2021-02-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'497', CAST(N'2021-01-09T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2021-02-08T00:00:00.000' AS DateTime), CAST(N'2021-02-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'498', CAST(N'2021-02-19T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-03-21T00:00:00.000' AS DateTime), CAST(N'2021-03-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'499', CAST(N'2021-02-27T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-03-29T00:00:00.000' AS DateTime), CAST(N'2021-03-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'5', CAST(N'2013-01-30T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2013-02-10T00:00:00.000' AS DateTime), CAST(N'2013-02-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'50', CAST(N'2013-11-13T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2013-11-20T00:00:00.000' AS DateTime), CAST(N'2013-11-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'500', CAST(N'2021-02-26T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-03-28T00:00:00.000' AS DateTime), CAST(N'2021-03-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'501', CAST(N'2021-02-26T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-03-28T00:00:00.000' AS DateTime), CAST(N'2021-03-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'502', CAST(N'2021-02-23T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-03-25T00:00:00.000' AS DateTime), CAST(N'2021-03-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'503', CAST(N'2021-02-19T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-03-21T00:00:00.000' AS DateTime), CAST(N'2021-03-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'504', CAST(N'2021-02-18T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-03-20T00:00:00.000' AS DateTime), CAST(N'2021-03-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'505', CAST(N'2021-02-15T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2021-03-17T00:00:00.000' AS DateTime), CAST(N'2021-03-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'506', CAST(N'2021-03-16T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2021-04-15T00:00:00.000' AS DateTime), CAST(N'2021-04-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'507', CAST(N'2021-03-02T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-04-01T00:00:00.000' AS DateTime), CAST(N'2021-04-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'508', CAST(N'2021-03-25T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-04-24T00:00:00.000' AS DateTime), CAST(N'2021-04-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'509', CAST(N'2021-03-23T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-04-22T00:00:00.000' AS DateTime), CAST(N'2021-04-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'51', CAST(N'2013-11-18T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2013-11-28T00:00:00.000' AS DateTime), CAST(N'2013-11-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'510', CAST(N'2021-03-02T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2021-04-01T00:00:00.000' AS DateTime), CAST(N'2021-04-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'511', CAST(N'2021-03-16T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-04-15T00:00:00.000' AS DateTime), CAST(N'2021-04-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'512', CAST(N'2021-04-11T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2021-05-11T00:00:00.000' AS DateTime), CAST(N'2021-05-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'513', CAST(N'2021-04-07T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2021-05-07T00:00:00.000' AS DateTime), CAST(N'2021-05-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'514', CAST(N'2021-04-16T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-05-16T00:00:00.000' AS DateTime), CAST(N'2021-05-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'515', CAST(N'2021-04-16T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-05-16T00:00:00.000' AS DateTime), CAST(N'2021-05-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'516', CAST(N'2021-04-18T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-05-18T00:00:00.000' AS DateTime), CAST(N'2021-05-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'517', CAST(N'2021-04-23T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-05-23T00:00:00.000' AS DateTime), CAST(N'2021-05-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'518', CAST(N'2021-04-27T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-05-27T00:00:00.000' AS DateTime), CAST(N'2021-05-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'519', CAST(N'2021-04-21T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2021-05-21T00:00:00.000' AS DateTime), CAST(N'2021-05-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'52', CAST(N'2013-11-22T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2013-11-30T00:00:00.000' AS DateTime), CAST(N'2013-11-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'520', CAST(N'2021-05-13T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-06-12T00:00:00.000' AS DateTime), CAST(N'2021-06-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'521', CAST(N'2021-05-21T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2021-06-20T00:00:00.000' AS DateTime), CAST(N'2021-06-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'522', CAST(N'2021-05-04T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-06-03T00:00:00.000' AS DateTime), CAST(N'2021-06-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'523', CAST(N'2021-05-24T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-06-23T00:00:00.000' AS DateTime), CAST(N'2021-06-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'524', CAST(N'2021-05-09T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2021-06-08T00:00:00.000' AS DateTime), CAST(N'2021-06-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'525', CAST(N'2021-05-09T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2021-06-08T00:00:00.000' AS DateTime), CAST(N'2021-06-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'526', CAST(N'2021-05-16T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2021-06-15T00:00:00.000' AS DateTime), CAST(N'2021-06-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'527', CAST(N'2021-05-13T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-06-12T00:00:00.000' AS DateTime), CAST(N'2021-06-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'528', CAST(N'2021-06-18T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-07-18T00:00:00.000' AS DateTime), CAST(N'2021-07-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'529', CAST(N'2021-06-13T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-07-13T00:00:00.000' AS DateTime), CAST(N'2021-07-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'53', CAST(N'2013-12-02T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2013-12-10T00:00:00.000' AS DateTime), CAST(N'2013-12-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'530', CAST(N'2021-06-28T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-07-28T00:00:00.000' AS DateTime), CAST(N'2021-07-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'531', CAST(N'2021-06-18T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-07-18T00:00:00.000' AS DateTime), CAST(N'2021-07-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'532', CAST(N'2021-06-06T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-07-06T00:00:00.000' AS DateTime), CAST(N'2021-07-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'533', CAST(N'2021-06-05T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2021-07-05T00:00:00.000' AS DateTime), CAST(N'2021-07-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'534', CAST(N'2021-06-21T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-07-21T00:00:00.000' AS DateTime), CAST(N'2021-07-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'535', CAST(N'2021-06-25T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-07-25T00:00:00.000' AS DateTime), CAST(N'2021-07-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'536', CAST(N'2021-07-08T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-08-07T00:00:00.000' AS DateTime), CAST(N'2021-08-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'537', CAST(N'2021-07-24T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2021-08-23T00:00:00.000' AS DateTime), CAST(N'2021-08-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'538', CAST(N'2021-07-10T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-08-09T00:00:00.000' AS DateTime), CAST(N'2021-08-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'539', CAST(N'2021-07-08T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-08-07T00:00:00.000' AS DateTime), CAST(N'2021-08-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'54', CAST(N'2013-12-03T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2013-12-10T00:00:00.000' AS DateTime), CAST(N'2013-12-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'540', CAST(N'2021-07-19T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-08-18T00:00:00.000' AS DateTime), CAST(N'2021-08-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'541', CAST(N'2021-07-20T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2021-08-19T00:00:00.000' AS DateTime), CAST(N'2021-08-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'542', CAST(N'2021-07-09T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-08-08T00:00:00.000' AS DateTime), CAST(N'2021-08-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'543', CAST(N'2021-07-20T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-08-19T00:00:00.000' AS DateTime), CAST(N'2021-08-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'544', CAST(N'2021-08-26T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-09-25T00:00:00.000' AS DateTime), CAST(N'2021-09-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'545', CAST(N'2021-08-05T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2021-09-04T00:00:00.000' AS DateTime), CAST(N'2021-09-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'546', CAST(N'2021-08-14T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2021-09-13T00:00:00.000' AS DateTime), CAST(N'2021-09-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'547', CAST(N'2021-08-18T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-09-17T00:00:00.000' AS DateTime), CAST(N'2021-09-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'548', CAST(N'2021-08-02T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-09-01T00:00:00.000' AS DateTime), CAST(N'2021-09-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'549', CAST(N'2021-08-18T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2021-09-17T00:00:00.000' AS DateTime), CAST(N'2021-09-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'55', CAST(N'2013-12-05T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2013-12-15T00:00:00.000' AS DateTime), CAST(N'2013-12-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'550', CAST(N'2021-08-06T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-09-05T00:00:00.000' AS DateTime), CAST(N'2021-09-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'551', CAST(N'2021-08-09T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2021-09-08T00:00:00.000' AS DateTime), CAST(N'2021-09-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'552', CAST(N'2021-09-11T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2021-10-11T00:00:00.000' AS DateTime), CAST(N'2021-10-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'553', CAST(N'2021-09-19T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-10-19T00:00:00.000' AS DateTime), CAST(N'2021-10-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'554', CAST(N'2021-09-17T00:00:00.000' AS DateTime), N'C70000', N'Open', CAST(N'2021-10-17T00:00:00.000' AS DateTime), CAST(N'2021-10-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'555', CAST(N'2021-09-07T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-10-07T00:00:00.000' AS DateTime), CAST(N'2021-10-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'556', CAST(N'2021-09-02T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-10-02T00:00:00.000' AS DateTime), CAST(N'2021-10-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'557', CAST(N'2021-09-11T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-10-11T00:00:00.000' AS DateTime), CAST(N'2021-10-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'558', CAST(N'2021-09-10T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2021-10-10T00:00:00.000' AS DateTime), CAST(N'2021-10-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'559', CAST(N'2021-09-25T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2021-10-25T00:00:00.000' AS DateTime), CAST(N'2021-10-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'56', CAST(N'2013-12-07T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-12-20T00:00:00.000' AS DateTime), CAST(N'2013-12-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'560', CAST(N'2021-09-05T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-10-05T00:00:00.000' AS DateTime), CAST(N'2021-10-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'561', CAST(N'2021-09-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2021-10-02T00:00:00.000' AS DateTime), CAST(N'2021-10-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'562', CAST(N'2021-09-04T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-10-04T00:00:00.000' AS DateTime), CAST(N'2021-10-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'563', CAST(N'2021-09-14T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2021-10-14T00:00:00.000' AS DateTime), CAST(N'2021-10-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'564', CAST(N'2021-10-07T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-11-06T00:00:00.000' AS DateTime), CAST(N'2021-11-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'565', CAST(N'2021-10-13T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2021-11-12T00:00:00.000' AS DateTime), CAST(N'2021-11-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'566', CAST(N'2021-10-28T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2021-11-27T00:00:00.000' AS DateTime), CAST(N'2021-11-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'567', CAST(N'2021-10-24T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-11-23T00:00:00.000' AS DateTime), CAST(N'2021-11-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'568', CAST(N'2021-10-16T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2021-11-15T00:00:00.000' AS DateTime), CAST(N'2021-11-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'569', CAST(N'2021-10-28T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2021-11-27T00:00:00.000' AS DateTime), CAST(N'2021-11-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'57', CAST(N'2013-12-11T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2013-12-20T00:00:00.000' AS DateTime), CAST(N'2013-12-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'570', CAST(N'2021-10-22T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2021-11-21T00:00:00.000' AS DateTime), CAST(N'2021-11-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'571', CAST(N'2021-10-14T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2021-11-13T00:00:00.000' AS DateTime), CAST(N'2021-11-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'572', CAST(N'2021-10-02T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-11-01T00:00:00.000' AS DateTime), CAST(N'2021-11-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'573', CAST(N'2021-11-26T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-12-26T00:00:00.000' AS DateTime), CAST(N'2021-12-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'574', CAST(N'2021-11-23T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-12-23T00:00:00.000' AS DateTime), CAST(N'2021-12-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'575', CAST(N'2021-11-26T00:00:00.000' AS DateTime), N'C30000', N'Open', CAST(N'2021-12-26T00:00:00.000' AS DateTime), CAST(N'2021-12-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'576', CAST(N'2021-11-17T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2021-12-17T00:00:00.000' AS DateTime), CAST(N'2021-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'577', CAST(N'2021-11-03T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2021-12-03T00:00:00.000' AS DateTime), CAST(N'2021-12-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'578', CAST(N'2021-11-18T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2021-12-18T00:00:00.000' AS DateTime), CAST(N'2021-12-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'579', CAST(N'2021-11-25T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-12-25T00:00:00.000' AS DateTime), CAST(N'2021-12-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'58', CAST(N'2013-12-12T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2013-12-22T00:00:00.000' AS DateTime), CAST(N'2013-12-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'580', CAST(N'2021-11-17T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2021-12-17T00:00:00.000' AS DateTime), CAST(N'2021-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'581', CAST(N'2021-11-12T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-12-12T00:00:00.000' AS DateTime), CAST(N'2021-12-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'582', CAST(N'2021-11-13T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2021-12-13T00:00:00.000' AS DateTime), CAST(N'2021-12-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'583', CAST(N'2021-11-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2021-12-17T00:00:00.000' AS DateTime), CAST(N'2021-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'584', CAST(N'2021-11-05T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2021-12-05T00:00:00.000' AS DateTime), CAST(N'2021-12-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'585', CAST(N'2021-12-18T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2022-01-17T00:00:00.000' AS DateTime), CAST(N'2022-01-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'586', CAST(N'2021-12-24T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-01-23T00:00:00.000' AS DateTime), CAST(N'2022-01-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'587', CAST(N'2021-12-15T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-01-14T00:00:00.000' AS DateTime), CAST(N'2022-01-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'588', CAST(N'2021-12-12T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-01-11T00:00:00.000' AS DateTime), CAST(N'2022-01-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'589', CAST(N'2021-12-23T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-01-22T00:00:00.000' AS DateTime), CAST(N'2022-01-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'59', CAST(N'2014-01-05T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-01-10T00:00:00.000' AS DateTime), CAST(N'2014-01-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'590', CAST(N'2021-12-05T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-01-04T00:00:00.000' AS DateTime), CAST(N'2022-01-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'591', CAST(N'2021-12-10T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-01-09T00:00:00.000' AS DateTime), CAST(N'2022-01-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'592', CAST(N'2021-12-04T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-01-03T00:00:00.000' AS DateTime), CAST(N'2022-01-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'593', CAST(N'2021-12-21T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2022-01-20T00:00:00.000' AS DateTime), CAST(N'2022-01-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'594', CAST(N'2021-12-04T00:00:00.000' AS DateTime), N'C25000', N'Open', CAST(N'2022-01-03T00:00:00.000' AS DateTime), CAST(N'2022-01-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'595', CAST(N'2021-12-19T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-01-18T00:00:00.000' AS DateTime), CAST(N'2022-01-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'596', CAST(N'2021-12-07T00:00:00.000' AS DateTime), N'C20000', N'Open', CAST(N'2022-01-06T00:00:00.000' AS DateTime), CAST(N'2022-01-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'597', CAST(N'2021-12-09T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2022-01-08T00:00:00.000' AS DateTime), CAST(N'2022-01-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'598', CAST(N'2021-12-02T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-01-01T00:00:00.000' AS DateTime), CAST(N'2022-01-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'599', CAST(N'2022-01-19T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-02-18T00:00:00.000' AS DateTime), CAST(N'2022-02-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'6', CAST(N'2013-02-15T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2013-02-25T00:00:00.000' AS DateTime), CAST(N'2013-02-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'60', CAST(N'2014-01-08T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-01-13T00:00:00.000' AS DateTime), CAST(N'2014-01-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'600', CAST(N'2022-01-29T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-02-28T00:00:00.000' AS DateTime), CAST(N'2022-02-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'601', CAST(N'2022-01-07T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-02-06T00:00:00.000' AS DateTime), CAST(N'2022-02-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'602', CAST(N'2022-01-06T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2022-02-05T00:00:00.000' AS DateTime), CAST(N'2022-02-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'603', CAST(N'2022-01-14T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-02-13T00:00:00.000' AS DateTime), CAST(N'2022-02-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'604', CAST(N'2022-01-08T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-02-07T00:00:00.000' AS DateTime), CAST(N'2022-02-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'605', CAST(N'2022-01-10T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-02-09T00:00:00.000' AS DateTime), CAST(N'2022-02-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'606', CAST(N'2022-01-14T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2022-02-13T00:00:00.000' AS DateTime), CAST(N'2022-02-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'607', CAST(N'2022-01-29T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-02-28T00:00:00.000' AS DateTime), CAST(N'2022-02-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'608', CAST(N'2022-01-14T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-02-13T00:00:00.000' AS DateTime), CAST(N'2022-02-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'609', CAST(N'2022-01-07T00:00:00.000' AS DateTime), N'C23900', N'Open', CAST(N'2022-02-06T00:00:00.000' AS DateTime), CAST(N'2022-02-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'61', CAST(N'2014-01-11T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-01-16T00:00:00.000' AS DateTime), CAST(N'2014-01-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'610', CAST(N'2022-02-07T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-03-09T00:00:00.000' AS DateTime), CAST(N'2022-03-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'611', CAST(N'2022-02-25T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-03-27T00:00:00.000' AS DateTime), CAST(N'2022-03-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'612', CAST(N'2022-02-05T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-03-07T00:00:00.000' AS DateTime), CAST(N'2022-03-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'613', CAST(N'2022-02-14T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2022-03-16T00:00:00.000' AS DateTime), CAST(N'2022-03-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'614', CAST(N'2022-02-07T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-03-09T00:00:00.000' AS DateTime), CAST(N'2022-03-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'615', CAST(N'2022-02-16T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-03-18T00:00:00.000' AS DateTime), CAST(N'2022-03-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'616', CAST(N'2022-02-24T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2022-03-26T00:00:00.000' AS DateTime), CAST(N'2022-03-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'617', CAST(N'2022-02-17T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2022-03-19T00:00:00.000' AS DateTime), CAST(N'2022-03-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'618', CAST(N'2022-02-16T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-03-18T00:00:00.000' AS DateTime), CAST(N'2022-03-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'619', CAST(N'2022-03-28T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-04-27T00:00:00.000' AS DateTime), CAST(N'2022-04-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'62', CAST(N'2014-01-14T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-01-19T00:00:00.000' AS DateTime), CAST(N'2014-01-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'620', CAST(N'2022-03-22T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-04-21T00:00:00.000' AS DateTime), CAST(N'2022-04-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'621', CAST(N'2022-03-15T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-04-14T00:00:00.000' AS DateTime), CAST(N'2022-04-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'622', CAST(N'2022-03-11T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2022-04-10T00:00:00.000' AS DateTime), CAST(N'2022-04-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'623', CAST(N'2022-03-16T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-04-15T00:00:00.000' AS DateTime), CAST(N'2022-04-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'624', CAST(N'2022-04-27T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-05-27T00:00:00.000' AS DateTime), CAST(N'2022-05-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'625', CAST(N'2022-04-15T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2022-05-15T00:00:00.000' AS DateTime), CAST(N'2022-05-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'626', CAST(N'2022-04-23T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-05-23T00:00:00.000' AS DateTime), CAST(N'2022-05-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'627', CAST(N'2022-04-19T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-05-19T00:00:00.000' AS DateTime), CAST(N'2022-05-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'628', CAST(N'2022-04-07T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-05-07T00:00:00.000' AS DateTime), CAST(N'2022-05-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'629', CAST(N'2022-04-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2022-05-13T00:00:00.000' AS DateTime), CAST(N'2022-05-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'63', CAST(N'2014-01-17T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-01-22T00:00:00.000' AS DateTime), CAST(N'2014-01-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'630', CAST(N'2022-04-21T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-05-21T00:00:00.000' AS DateTime), CAST(N'2022-05-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'631', CAST(N'2022-05-28T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-06-27T00:00:00.000' AS DateTime), CAST(N'2022-06-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'632', CAST(N'2022-05-21T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-06-20T00:00:00.000' AS DateTime), CAST(N'2022-06-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'633', CAST(N'2022-05-15T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-06-14T00:00:00.000' AS DateTime), CAST(N'2022-06-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'634', CAST(N'2022-05-04T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-06-03T00:00:00.000' AS DateTime), CAST(N'2022-06-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'635', CAST(N'2022-05-04T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-06-03T00:00:00.000' AS DateTime), CAST(N'2022-06-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'636', CAST(N'2022-05-05T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-06-04T00:00:00.000' AS DateTime), CAST(N'2022-06-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'637', CAST(N'2022-06-20T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2022-07-20T00:00:00.000' AS DateTime), CAST(N'2022-07-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'638', CAST(N'2022-06-14T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2022-07-14T00:00:00.000' AS DateTime), CAST(N'2022-07-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'639', CAST(N'2022-06-24T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-07-24T00:00:00.000' AS DateTime), CAST(N'2022-07-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'64', CAST(N'2014-01-20T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-01-25T00:00:00.000' AS DateTime), CAST(N'2014-01-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'640', CAST(N'2022-06-21T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-07-21T00:00:00.000' AS DateTime), CAST(N'2022-07-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'641', CAST(N'2022-06-18T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2022-07-18T00:00:00.000' AS DateTime), CAST(N'2022-07-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'642', CAST(N'2022-06-17T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-07-17T00:00:00.000' AS DateTime), CAST(N'2022-07-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'643', CAST(N'2022-06-13T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2022-07-13T00:00:00.000' AS DateTime), CAST(N'2022-07-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'644', CAST(N'2022-06-09T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-07-09T00:00:00.000' AS DateTime), CAST(N'2022-07-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'645', CAST(N'2022-06-23T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-07-23T00:00:00.000' AS DateTime), CAST(N'2022-07-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'646', CAST(N'2022-06-18T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-07-18T00:00:00.000' AS DateTime), CAST(N'2022-07-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'647', CAST(N'2022-07-27T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-08-26T00:00:00.000' AS DateTime), CAST(N'2022-08-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'648', CAST(N'2022-07-03T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-08-02T00:00:00.000' AS DateTime), CAST(N'2022-08-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'649', CAST(N'2022-07-08T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-08-07T00:00:00.000' AS DateTime), CAST(N'2022-08-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'65', CAST(N'2014-01-23T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-01-28T00:00:00.000' AS DateTime), CAST(N'2014-01-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'650', CAST(N'2022-07-14T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-08-13T00:00:00.000' AS DateTime), CAST(N'2022-08-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'651', CAST(N'2022-07-08T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-08-07T00:00:00.000' AS DateTime), CAST(N'2022-08-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'652', CAST(N'2022-07-13T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-08-12T00:00:00.000' AS DateTime), CAST(N'2022-08-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'653', CAST(N'2022-07-05T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2022-08-04T00:00:00.000' AS DateTime), CAST(N'2022-08-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'654', CAST(N'2022-08-26T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2022-09-25T00:00:00.000' AS DateTime), CAST(N'2022-09-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'655', CAST(N'2022-08-14T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-09-13T00:00:00.000' AS DateTime), CAST(N'2022-09-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'656', CAST(N'2022-08-16T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-09-15T00:00:00.000' AS DateTime), CAST(N'2022-09-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'657', CAST(N'2022-08-18T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-09-17T00:00:00.000' AS DateTime), CAST(N'2022-09-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'658', CAST(N'2022-08-02T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-09-01T00:00:00.000' AS DateTime), CAST(N'2022-09-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'659', CAST(N'2022-08-02T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2022-09-01T00:00:00.000' AS DateTime), CAST(N'2022-09-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'66', CAST(N'2014-01-26T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-01-31T00:00:00.000' AS DateTime), CAST(N'2014-01-31T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'660', CAST(N'2022-08-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2022-09-06T00:00:00.000' AS DateTime), CAST(N'2022-09-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'661', CAST(N'2022-08-23T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2022-09-22T00:00:00.000' AS DateTime), CAST(N'2022-09-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'662', CAST(N'2022-09-13T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-10-13T00:00:00.000' AS DateTime), CAST(N'2022-10-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'663', CAST(N'2022-09-17T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2022-10-17T00:00:00.000' AS DateTime), CAST(N'2022-10-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'664', CAST(N'2022-09-14T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-10-14T00:00:00.000' AS DateTime), CAST(N'2022-10-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'665', CAST(N'2022-09-13T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-10-13T00:00:00.000' AS DateTime), CAST(N'2022-10-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'666', CAST(N'2022-09-10T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-10-10T00:00:00.000' AS DateTime), CAST(N'2022-10-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'667', CAST(N'2022-09-16T00:00:00.000' AS DateTime), N'C70000', N'Open', CAST(N'2022-10-16T00:00:00.000' AS DateTime), CAST(N'2022-10-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'668', CAST(N'2022-09-09T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2022-10-09T00:00:00.000' AS DateTime), CAST(N'2022-10-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'669', CAST(N'2022-10-12T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2022-11-11T00:00:00.000' AS DateTime), CAST(N'2022-11-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'67', CAST(N'2014-02-03T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-02-08T00:00:00.000' AS DateTime), CAST(N'2014-02-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'670', CAST(N'2022-10-22T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-11-21T00:00:00.000' AS DateTime), CAST(N'2022-11-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'671', CAST(N'2022-10-18T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-11-17T00:00:00.000' AS DateTime), CAST(N'2022-11-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'672', CAST(N'2022-10-07T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-11-06T00:00:00.000' AS DateTime), CAST(N'2022-11-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'673', CAST(N'2022-10-12T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-11-11T00:00:00.000' AS DateTime), CAST(N'2022-11-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'674', CAST(N'2022-10-12T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-11-11T00:00:00.000' AS DateTime), CAST(N'2022-11-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'675', CAST(N'2022-10-14T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2022-11-13T00:00:00.000' AS DateTime), CAST(N'2022-11-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'676', CAST(N'2022-10-15T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-11-14T00:00:00.000' AS DateTime), CAST(N'2022-11-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'677', CAST(N'2022-10-10T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-11-09T00:00:00.000' AS DateTime), CAST(N'2022-11-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'678', CAST(N'2022-11-17T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-12-17T00:00:00.000' AS DateTime), CAST(N'2022-12-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'679', CAST(N'2022-11-21T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-12-21T00:00:00.000' AS DateTime), CAST(N'2022-12-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'68', CAST(N'2014-02-06T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-02-11T00:00:00.000' AS DateTime), CAST(N'2014-02-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'680', CAST(N'2022-11-18T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2022-12-18T00:00:00.000' AS DateTime), CAST(N'2022-12-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'681', CAST(N'2022-11-23T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2022-12-23T00:00:00.000' AS DateTime), CAST(N'2022-12-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'682', CAST(N'2022-11-24T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2022-12-24T00:00:00.000' AS DateTime), CAST(N'2022-12-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'683', CAST(N'2022-11-14T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2022-12-14T00:00:00.000' AS DateTime), CAST(N'2022-12-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'684', CAST(N'2022-11-24T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2022-12-24T00:00:00.000' AS DateTime), CAST(N'2022-12-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'685', CAST(N'2022-11-26T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2022-12-26T00:00:00.000' AS DateTime), CAST(N'2022-12-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'686', CAST(N'2022-11-18T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2022-12-18T00:00:00.000' AS DateTime), CAST(N'2022-12-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'687', CAST(N'2022-11-04T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2022-12-04T00:00:00.000' AS DateTime), CAST(N'2022-12-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'688', CAST(N'2022-12-05T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-01-04T00:00:00.000' AS DateTime), CAST(N'2023-01-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'689', CAST(N'2022-12-09T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-01-08T00:00:00.000' AS DateTime), CAST(N'2023-01-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'69', CAST(N'2014-02-09T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-02-14T00:00:00.000' AS DateTime), CAST(N'2014-02-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'690', CAST(N'2022-12-09T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-01-08T00:00:00.000' AS DateTime), CAST(N'2023-01-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'691', CAST(N'2022-12-27T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-01-26T00:00:00.000' AS DateTime), CAST(N'2023-01-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'692', CAST(N'2022-12-07T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-01-06T00:00:00.000' AS DateTime), CAST(N'2023-01-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'693', CAST(N'2022-12-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2023-01-06T00:00:00.000' AS DateTime), CAST(N'2023-01-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'694', CAST(N'2022-12-06T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2023-01-05T00:00:00.000' AS DateTime), CAST(N'2023-01-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'695', CAST(N'2022-12-09T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2023-01-08T00:00:00.000' AS DateTime), CAST(N'2023-01-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'696', CAST(N'2022-12-17T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2023-01-16T00:00:00.000' AS DateTime), CAST(N'2023-01-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'697', CAST(N'2022-12-26T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2023-01-25T00:00:00.000' AS DateTime), CAST(N'2023-01-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'698', CAST(N'2022-12-28T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-01-27T00:00:00.000' AS DateTime), CAST(N'2023-01-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'699', CAST(N'2022-12-04T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-01-03T00:00:00.000' AS DateTime), CAST(N'2023-01-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'7', CAST(N'2013-02-21T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2013-03-03T00:00:00.000' AS DateTime), CAST(N'2013-03-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'70', CAST(N'2014-02-12T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-02-17T00:00:00.000' AS DateTime), CAST(N'2014-02-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'700', CAST(N'2023-01-19T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-02-18T00:00:00.000' AS DateTime), CAST(N'2023-02-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'701', CAST(N'2023-01-25T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-02-24T00:00:00.000' AS DateTime), CAST(N'2023-02-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'702', CAST(N'2023-01-07T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2023-02-06T00:00:00.000' AS DateTime), CAST(N'2023-02-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'703', CAST(N'2023-01-14T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2023-02-13T00:00:00.000' AS DateTime), CAST(N'2023-02-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'704', CAST(N'2023-01-12T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2023-02-11T00:00:00.000' AS DateTime), CAST(N'2023-02-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'705', CAST(N'2023-01-04T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2023-02-03T00:00:00.000' AS DateTime), CAST(N'2023-02-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'706', CAST(N'2023-01-28T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2023-02-27T00:00:00.000' AS DateTime), CAST(N'2023-02-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'707', CAST(N'2023-01-17T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-02-16T00:00:00.000' AS DateTime), CAST(N'2023-02-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'708', CAST(N'2023-01-11T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2023-02-10T00:00:00.000' AS DateTime), CAST(N'2023-02-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'709', CAST(N'2023-01-26T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2023-02-25T00:00:00.000' AS DateTime), CAST(N'2023-02-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'71', CAST(N'2014-02-15T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-02-20T00:00:00.000' AS DateTime), CAST(N'2014-02-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'710', CAST(N'2023-01-19T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-02-18T00:00:00.000' AS DateTime), CAST(N'2023-02-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'711', CAST(N'2023-01-26T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2023-02-25T00:00:00.000' AS DateTime), CAST(N'2023-02-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'712', CAST(N'2023-01-25T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2023-02-24T00:00:00.000' AS DateTime), CAST(N'2023-02-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'713', CAST(N'2023-01-07T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2023-02-06T00:00:00.000' AS DateTime), CAST(N'2023-02-06T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'714', CAST(N'2023-02-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-03-18T00:00:00.000' AS DateTime), CAST(N'2023-03-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'715', CAST(N'2023-02-09T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-03-10T00:00:00.000' AS DateTime), CAST(N'2023-03-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'716', CAST(N'2023-02-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-03-18T00:00:00.000' AS DateTime), CAST(N'2023-03-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'717', CAST(N'2023-02-02T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2023-03-03T00:00:00.000' AS DateTime), CAST(N'2023-03-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'718', CAST(N'2023-02-10T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2023-03-11T00:00:00.000' AS DateTime), CAST(N'2023-03-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'719', CAST(N'2023-02-25T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2023-03-26T00:00:00.000' AS DateTime), CAST(N'2023-03-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'72', CAST(N'2014-02-18T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-02-23T00:00:00.000' AS DateTime), CAST(N'2014-02-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'720', CAST(N'2023-02-16T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-03-17T00:00:00.000' AS DateTime), CAST(N'2023-03-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'721', CAST(N'2023-02-21T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2023-03-22T00:00:00.000' AS DateTime), CAST(N'2023-03-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'722', CAST(N'2023-02-04T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-03-05T00:00:00.000' AS DateTime), CAST(N'2023-03-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'723', CAST(N'2023-03-17T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-04-16T00:00:00.000' AS DateTime), CAST(N'2023-04-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'724', CAST(N'2023-03-15T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2023-04-14T00:00:00.000' AS DateTime), CAST(N'2023-04-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'725', CAST(N'2023-03-06T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2023-04-05T00:00:00.000' AS DateTime), CAST(N'2023-04-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'726', CAST(N'2023-03-29T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-04-28T00:00:00.000' AS DateTime), CAST(N'2023-04-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'727', CAST(N'2023-03-06T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2023-04-05T00:00:00.000' AS DateTime), CAST(N'2023-04-05T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'728', CAST(N'2023-03-02T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2023-04-01T00:00:00.000' AS DateTime), CAST(N'2023-04-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'729', CAST(N'2023-03-10T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-04-09T00:00:00.000' AS DateTime), CAST(N'2023-04-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'73', CAST(N'2014-02-21T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-02-26T00:00:00.000' AS DateTime), CAST(N'2014-02-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'730', CAST(N'2023-03-29T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-04-28T00:00:00.000' AS DateTime), CAST(N'2023-04-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'731', CAST(N'2023-03-04T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-04-03T00:00:00.000' AS DateTime), CAST(N'2023-04-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'732', CAST(N'2023-03-04T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2023-04-03T00:00:00.000' AS DateTime), CAST(N'2023-04-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'733', CAST(N'2023-04-13T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2023-05-13T00:00:00.000' AS DateTime), CAST(N'2023-05-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'734', CAST(N'2023-04-02T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-05-02T00:00:00.000' AS DateTime), CAST(N'2023-05-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'735', CAST(N'2023-04-27T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2023-05-27T00:00:00.000' AS DateTime), CAST(N'2023-05-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'736', CAST(N'2023-04-29T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-05-29T00:00:00.000' AS DateTime), CAST(N'2023-05-29T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'737', CAST(N'2023-04-08T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-05-08T00:00:00.000' AS DateTime), CAST(N'2023-05-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'738', CAST(N'2023-04-13T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-05-13T00:00:00.000' AS DateTime), CAST(N'2023-05-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'739', CAST(N'2023-04-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-05-02T00:00:00.000' AS DateTime), CAST(N'2023-05-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'74', CAST(N'2014-02-24T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-03-01T00:00:00.000' AS DateTime), CAST(N'2014-03-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'740', CAST(N'2023-04-13T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-05-13T00:00:00.000' AS DateTime), CAST(N'2023-05-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'741', CAST(N'2023-04-10T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2023-05-10T00:00:00.000' AS DateTime), CAST(N'2023-05-10T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'742', CAST(N'2023-04-28T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-05-28T00:00:00.000' AS DateTime), CAST(N'2023-05-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'743', CAST(N'2023-05-25T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2023-06-24T00:00:00.000' AS DateTime), CAST(N'2023-06-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'744', CAST(N'2023-05-05T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2023-06-04T00:00:00.000' AS DateTime), CAST(N'2023-06-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'745', CAST(N'2023-05-09T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2023-06-08T00:00:00.000' AS DateTime), CAST(N'2023-06-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'746', CAST(N'2023-05-02T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2023-06-01T00:00:00.000' AS DateTime), CAST(N'2023-06-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'747', CAST(N'2023-05-02T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2023-06-01T00:00:00.000' AS DateTime), CAST(N'2023-06-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'748', CAST(N'2023-05-16T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-06-15T00:00:00.000' AS DateTime), CAST(N'2023-06-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'749', CAST(N'2023-05-18T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-06-17T00:00:00.000' AS DateTime), CAST(N'2023-06-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'75', CAST(N'2014-03-07T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-03-12T00:00:00.000' AS DateTime), CAST(N'2014-03-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'750', CAST(N'2023-05-09T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-06-08T00:00:00.000' AS DateTime), CAST(N'2023-06-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'751', CAST(N'2023-05-21T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2023-06-20T00:00:00.000' AS DateTime), CAST(N'2023-06-20T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'752', CAST(N'2023-05-08T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-06-07T00:00:00.000' AS DateTime), CAST(N'2023-06-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'753', CAST(N'2023-05-29T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-06-28T00:00:00.000' AS DateTime), CAST(N'2023-06-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'754', CAST(N'2023-05-28T00:00:00.000' AS DateTime), N'C99999', N'Open', CAST(N'2023-06-27T00:00:00.000' AS DateTime), CAST(N'2023-06-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'755', CAST(N'2023-06-25T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-07-25T00:00:00.000' AS DateTime), CAST(N'2023-07-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'756', CAST(N'2023-06-17T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2023-07-17T00:00:00.000' AS DateTime), CAST(N'2023-07-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'757', CAST(N'2023-06-16T00:00:00.000' AS DateTime), N'C40000', N'Open', CAST(N'2023-07-16T00:00:00.000' AS DateTime), CAST(N'2023-07-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'758', CAST(N'2023-06-16T00:00:00.000' AS DateTime), N'C26000', N'Completed', CAST(N'2023-07-16T00:00:00.000' AS DateTime), CAST(N'2023-07-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'759', CAST(N'2023-06-15T00:00:00.000' AS DateTime), N'C20000', N'Open', CAST(N'2023-07-15T00:00:00.000' AS DateTime), CAST(N'2023-07-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'76', CAST(N'2014-03-10T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-03-15T00:00:00.000' AS DateTime), CAST(N'2014-03-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'760', CAST(N'2023-06-13T00:00:00.000' AS DateTime), N'C99998', N'Completed', CAST(N'2023-07-13T00:00:00.000' AS DateTime), CAST(N'2023-07-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'761', CAST(N'2023-06-22T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-07-22T00:00:00.000' AS DateTime), CAST(N'2023-07-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'762', CAST(N'2023-06-17T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-07-17T00:00:00.000' AS DateTime), CAST(N'2023-07-17T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'763', CAST(N'2023-06-27T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-07-27T00:00:00.000' AS DateTime), CAST(N'2023-07-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'764', CAST(N'2023-06-04T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2023-07-04T00:00:00.000' AS DateTime), CAST(N'2023-07-04T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'765', CAST(N'2023-07-27T00:00:00.000' AS DateTime), N'C25000', N'Completed', CAST(N'2023-08-26T00:00:00.000' AS DateTime), CAST(N'2023-08-26T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'766', CAST(N'2023-07-09T00:00:00.000' AS DateTime), N'C42000', N'Open', CAST(N'2023-08-08T00:00:00.000' AS DateTime), CAST(N'2023-08-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'767', CAST(N'2023-07-22T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2023-08-21T00:00:00.000' AS DateTime), CAST(N'2023-08-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'768', CAST(N'2023-07-17T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2023-08-16T00:00:00.000' AS DateTime), CAST(N'2023-08-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'769', CAST(N'2023-07-16T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2023-08-15T00:00:00.000' AS DateTime), CAST(N'2023-08-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'77', CAST(N'2014-03-13T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-03-18T00:00:00.000' AS DateTime), CAST(N'2014-03-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'770', CAST(N'2023-07-17T00:00:00.000' AS DateTime), N'C99999', N'Open', CAST(N'2023-08-16T00:00:00.000' AS DateTime), CAST(N'2023-08-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'771', CAST(N'2023-07-17T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-08-16T00:00:00.000' AS DateTime), CAST(N'2023-08-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'772', CAST(N'2023-07-12T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2023-08-11T00:00:00.000' AS DateTime), CAST(N'2023-08-11T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'773', CAST(N'2023-07-28T00:00:00.000' AS DateTime), N'C70000', N'Open', CAST(N'2023-08-27T00:00:00.000' AS DateTime), CAST(N'2023-08-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'774', CAST(N'2023-07-25T00:00:00.000' AS DateTime), N'C30000', N'Open', CAST(N'2023-08-24T00:00:00.000' AS DateTime), CAST(N'2023-08-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'775', CAST(N'2023-07-22T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2023-08-21T00:00:00.000' AS DateTime), CAST(N'2023-08-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'776', CAST(N'2023-07-14T00:00:00.000' AS DateTime), N'C23900', N'Open', CAST(N'2023-08-13T00:00:00.000' AS DateTime), CAST(N'2023-08-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'777', CAST(N'2023-07-08T00:00:00.000' AS DateTime), N'C99999', N'Completed', CAST(N'2023-08-07T00:00:00.000' AS DateTime), CAST(N'2023-08-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'778', CAST(N'2023-08-26T00:00:00.000' AS DateTime), N'C42000', N'Open', CAST(N'2023-09-25T00:00:00.000' AS DateTime), CAST(N'2023-09-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'779', CAST(N'2023-08-14T00:00:00.000' AS DateTime), N'C26000', N'Open', CAST(N'2023-09-13T00:00:00.000' AS DateTime), CAST(N'2023-09-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'78', CAST(N'2014-03-16T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-03-21T00:00:00.000' AS DateTime), CAST(N'2014-03-21T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'780', CAST(N'2023-08-24T00:00:00.000' AS DateTime), N'C25000', N'Open', CAST(N'2023-09-23T00:00:00.000' AS DateTime), CAST(N'2023-09-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'781', CAST(N'2023-08-02T00:00:00.000' AS DateTime), N'C70000', N'Open', CAST(N'2023-09-01T00:00:00.000' AS DateTime), CAST(N'2023-09-01T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'782', CAST(N'2023-08-14T00:00:00.000' AS DateTime), N'C60000', N'Open', CAST(N'2023-09-13T00:00:00.000' AS DateTime), CAST(N'2023-09-13T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'783', CAST(N'2023-08-09T00:00:00.000' AS DateTime), N'C20000', N'Open', CAST(N'2023-09-08T00:00:00.000' AS DateTime), CAST(N'2023-09-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'784', CAST(N'2023-08-16T00:00:00.000' AS DateTime), N'C70000', N'Open', CAST(N'2023-09-15T00:00:00.000' AS DateTime), CAST(N'2023-09-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'785', CAST(N'2023-08-29T00:00:00.000' AS DateTime), N'C42000', N'Open', CAST(N'2023-09-28T00:00:00.000' AS DateTime), CAST(N'2023-09-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'786', CAST(N'2023-08-25T00:00:00.000' AS DateTime), N'C26000', N'Open', CAST(N'2023-09-24T00:00:00.000' AS DateTime), CAST(N'2023-09-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'787', CAST(N'2023-08-26T00:00:00.000' AS DateTime), N'C20000', N'Open', CAST(N'2023-09-25T00:00:00.000' AS DateTime), CAST(N'2023-09-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'788', CAST(N'2023-08-29T00:00:00.000' AS DateTime), N'C26000', N'Open', CAST(N'2023-09-28T00:00:00.000' AS DateTime), CAST(N'2023-09-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'789', CAST(N'2023-08-15T00:00:00.000' AS DateTime), N'C70000', N'Open', CAST(N'2023-09-14T00:00:00.000' AS DateTime), CAST(N'2023-09-14T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'79', CAST(N'2014-03-19T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-03-24T00:00:00.000' AS DateTime), CAST(N'2014-03-24T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'790', CAST(N'2023-08-23T00:00:00.000' AS DateTime), N'C42000', N'Open', CAST(N'2023-09-22T00:00:00.000' AS DateTime), CAST(N'2023-09-22T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'8', CAST(N'2013-02-25T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2013-03-07T00:00:00.000' AS DateTime), CAST(N'2013-03-07T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'80', CAST(N'2014-03-22T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-03-27T00:00:00.000' AS DateTime), CAST(N'2014-03-27T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'81', CAST(N'2014-03-25T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-03-30T00:00:00.000' AS DateTime), CAST(N'2014-03-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'82', CAST(N'2014-03-28T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-03-30T00:00:00.000' AS DateTime), CAST(N'2014-03-30T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'83', CAST(N'2014-04-08T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-04-18T00:00:00.000' AS DateTime), CAST(N'2014-04-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'84', CAST(N'2014-04-18T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-04-28T00:00:00.000' AS DateTime), CAST(N'2014-04-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'85', CAST(N'2014-04-28T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-05-08T00:00:00.000' AS DateTime), CAST(N'2014-05-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'86', CAST(N'2014-05-13T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-05-23T00:00:00.000' AS DateTime), CAST(N'2014-05-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'87', CAST(N'2014-05-18T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-05-28T00:00:00.000' AS DateTime), CAST(N'2014-05-28T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'88', CAST(N'2014-05-23T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-06-02T00:00:00.000' AS DateTime), CAST(N'2014-06-02T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'89', CAST(N'2014-06-02T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-06-12T00:00:00.000' AS DateTime), CAST(N'2014-06-12T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'9', CAST(N'2013-03-05T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2013-03-15T00:00:00.000' AS DateTime), CAST(N'2013-03-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'90', CAST(N'2014-06-08T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-06-18T00:00:00.000' AS DateTime), CAST(N'2014-06-18T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'91', CAST(N'2014-06-13T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-06-23T00:00:00.000' AS DateTime), CAST(N'2014-06-23T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'92', CAST(N'2014-06-23T00:00:00.000' AS DateTime), N'C23900', N'Completed', CAST(N'2014-07-03T00:00:00.000' AS DateTime), CAST(N'2014-07-03T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'93', CAST(N'2014-06-28T00:00:00.000' AS DateTime), N'C30000', N'Completed', CAST(N'2014-07-08T00:00:00.000' AS DateTime), CAST(N'2014-07-08T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'94', CAST(N'2014-07-05T00:00:00.000' AS DateTime), N'C40000', N'Completed', CAST(N'2014-07-15T00:00:00.000' AS DateTime), CAST(N'2014-07-15T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'95', CAST(N'2014-07-09T00:00:00.000' AS DateTime), N'C42000', N'Completed', CAST(N'2014-07-19T00:00:00.000' AS DateTime), CAST(N'2014-07-19T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'96', CAST(N'2014-07-15T00:00:00.000' AS DateTime), N'C50000', N'Completed', CAST(N'2014-07-25T00:00:00.000' AS DateTime), CAST(N'2014-07-25T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'97', CAST(N'2014-07-21T00:00:00.000' AS DateTime), N'C60000', N'Completed', CAST(N'2014-07-31T00:00:00.000' AS DateTime), CAST(N'2014-07-31T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'98', CAST(N'2014-07-30T00:00:00.000' AS DateTime), N'C70000', N'Completed', CAST(N'2014-08-09T00:00:00.000' AS DateTime), CAST(N'2014-08-09T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrder] ([OrderID], [OrderTime], [CustomerID], [Status], [Deadline], [EstimatedEndTime]) VALUES (N'99', CAST(N'2014-08-06T00:00:00.000' AS DateTime), N'C20000', N'Completed', CAST(N'2014-08-16T00:00:00.000' AS DateTime), CAST(N'2014-08-16T00:00:00.000' AS DateTime))
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'1', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'1', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'1', N'2', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'1', N'3', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'1', N'4', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'10', N'0', N'S10000', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'10', N'1', N'P10003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'10', N'2', N'P10004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'100', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'100', N'1', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'100', N'2', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'101', N'0', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'101', N'1', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'101', N'2', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'102', N'0', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'102', N'1', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'102', N'2', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'103', N'0', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'103', N'1', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'103', N'2', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'104', N'0', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'104', N'1', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'104', N'2', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'105', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'105', N'1', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'105', N'2', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'106', N'0', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'106', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'106', N'2', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'107', N'0', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'107', N'1', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'107', N'2', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'108', N'0', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'108', N'1', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'108', N'2', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'109', N'0', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'109', N'1', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'109', N'2', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'11', N'0', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'11', N'1', N'C00009', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'11', N'2', N'C00008', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'11', N'3', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'11', N'4', N'C00006', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'110', N'0', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'110', N'1', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'110', N'2', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'111', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'111', N'1', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'111', N'2', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'112', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'112', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'112', N'2', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'113', N'0', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'113', N'1', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'113', N'2', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'114', N'0', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'114', N'1', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'114', N'2', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'115', N'0', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'115', N'1', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'115', N'2', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'116', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'116', N'1', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'116', N'2', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'117', N'0', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'117', N'1', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'117', N'2', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'118', N'0', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'118', N'1', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'118', N'2', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'119', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'119', N'1', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'119', N'2', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'12', N'0', N'A00006', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'12', N'1', N'B10000', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'12', N'2', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'12', N'3', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'12', N'4', N'LM4029MC', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'120', N'0', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'120', N'1', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'120', N'2', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'121', N'0', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'121', N'1', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'121', N'2', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'122', N'0', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'122', N'1', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'122', N'2', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'123', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'123', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'123', N'2', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'124', N'0', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'124', N'1', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'124', N'2', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'125', N'0', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'125', N'1', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'125', N'2', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'126', N'0', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'126', N'1', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'126', N'2', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'127', N'0', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'127', N'1', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'127', N'2', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'128', N'0', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'128', N'1', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'128', N'2', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'129', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'129', N'1', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'129', N'2', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'13', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'13', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'13', N'2', N'LM4029MC', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'130', N'0', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'130', N'1', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'130', N'2', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'131', N'0', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'131', N'1', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'131', N'2', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'132', N'0', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'132', N'1', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'132', N'2', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'133', N'0', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'133', N'1', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'133', N'2', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'134', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'134', N'1', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'134', N'2', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'135', N'0', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'135', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'135', N'2', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'136', N'0', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'136', N'1', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'136', N'2', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'137', N'0', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'137', N'1', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'137', N'2', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'138', N'0', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'138', N'1', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'138', N'2', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'139', N'0', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'139', N'1', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'139', N'2', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'14', N'0', N'C00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'14', N'1', N'A00002', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'14', N'2', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'14', N'3', N'C00006', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'14', N'4', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'14', N'5', N'S10000', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'140', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'140', N'1', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'140', N'2', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'141', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'141', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'141', N'2', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'142', N'0', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'142', N'1', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'142', N'2', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'143', N'0', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'143', N'1', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'143', N'2', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'144', N'0', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'144', N'1', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'144', N'2', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'145', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'145', N'1', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'145', N'2', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'146', N'0', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'146', N'1', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'146', N'2', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'147', N'0', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'147', N'1', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'147', N'2', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'148', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'148', N'1', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'148', N'2', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'149', N'0', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'149', N'1', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'149', N'2', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'15', N'0', N'S10000', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'15', N'1', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'15', N'2', N'P10003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'15', N'3', N'P10004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'150', N'0', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'150', N'1', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'150', N'2', N'A00001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'151', N'0', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'151', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'151', N'2', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'152', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'152', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'152', N'2', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'153', N'0', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'153', N'1', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'153', N'2', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'154', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'154', N'1', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'154', N'2', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'155', N'0', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'155', N'1', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'155', N'2', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'156', N'0', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'156', N'1', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'156', N'2', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'157', N'0', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'157', N'1', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'157', N'2', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'158', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'158', N'1', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'158', N'2', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'159', N'0', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'159', N'1', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'159', N'2', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'16', N'0', N'A00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'16', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'160', N'0', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'160', N'1', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'160', N'2', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'161', N'0', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'161', N'1', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'161', N'2', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'162', N'0', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'162', N'1', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'162', N'2', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'163', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'163', N'1', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'163', N'2', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'164', N'0', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'164', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'164', N'2', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'165', N'0', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'165', N'1', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'165', N'2', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'166', N'0', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'166', N'1', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'166', N'2', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'167', N'0', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'167', N'1', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'167', N'2', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'168', N'0', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'168', N'1', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'168', N'2', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'169', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'169', N'1', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'169', N'2', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'17', N'0', N'A00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'17', N'1', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'17', N'2', N'P10001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'17', N'3', N'P10002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'17', N'4', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'17', N'5', N'P10004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'17', N'6', N'LM4029MC', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'170', N'0', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'170', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'170', N'2', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'171', N'0', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'171', N'1', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'171', N'2', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'172', N'0', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'172', N'1', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'172', N'2', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'173', N'0', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'173', N'1', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'173', N'2', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'174', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'174', N'1', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'174', N'2', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'175', N'0', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'175', N'1', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'175', N'2', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'176', N'0', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'176', N'1', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'176', N'2', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'177', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'177', N'1', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'177', N'2', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'178', N'0', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'178', N'1', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'178', N'2', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'179', N'0', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'179', N'1', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'179', N'2', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'18', N'0', N'S10000', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'18', N'1', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'18', N'2', N'P10004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'180', N'0', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'180', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'180', N'2', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'181', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'181', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'181', N'2', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'182', N'0', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'182', N'1', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'182', N'2', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'183', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'183', N'1', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'183', N'2', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'184', N'0', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'184', N'1', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'184', N'2', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'185', N'0', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'185', N'1', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'185', N'2', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'186', N'0', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'186', N'1', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'186', N'2', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'187', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'187', N'1', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'187', N'2', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'188', N'0', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'188', N'1', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'188', N'2', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'189', N'0', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'189', N'1', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'189', N'2', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'19', N'0', N'C00005', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'19', N'1', N'C00002', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'19', N'2', N'C00003', CAST(16.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'19', N'3', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'19', N'4', N'A00005', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'190', N'0', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'190', N'1', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'190', N'2', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'191', N'0', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'191', N'1', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'191', N'2', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'192', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'192', N'1', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'192', N'2', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'193', N'0', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'193', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'193', N'2', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'194', N'0', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'194', N'1', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'194', N'2', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'195', N'0', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'195', N'1', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'195', N'2', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'196', N'0', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'196', N'1', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'196', N'2', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'197', N'0', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'197', N'1', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'197', N'2', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'198', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'198', N'1', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'198', N'2', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'199', N'0', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'199', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'199', N'2', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'2', N'0', N'A00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'2', N'1', N'B10000', CAST(200.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'20', N'0', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'20', N'1', N'B10000', CAST(200.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'20', N'2', N'A00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'20', N'3', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'20', N'4', N'LM4029MC', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'20', N'5', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'20', N'6', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'200', N'0', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'200', N'1', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'200', N'2', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'201', N'0', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'201', N'1', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'201', N'2', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'202', N'0', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'202', N'1', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'202', N'2', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'203', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'203', N'1', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'203', N'2', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'204', N'0', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'204', N'1', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'204', N'2', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'205', N'0', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'205', N'1', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'205', N'2', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'206', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'206', N'1', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'206', N'2', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'207', N'0', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'207', N'1', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'207', N'2', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'208', N'0', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'208', N'1', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'208', N'2', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'209', N'0', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'209', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'209', N'2', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'21', N'0', N'S10000', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'21', N'1', N'P10002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'21', N'2', N'P10003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'210', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'210', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'210', N'2', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'211', N'0', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'211', N'1', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'211', N'2', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'212', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'212', N'1', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'212', N'2', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'213', N'0', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'213', N'1', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'213', N'2', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'214', N'0', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'214', N'1', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'214', N'2', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'215', N'0', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'215', N'1', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'215', N'2', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'216', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'216', N'1', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'216', N'2', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'217', N'0', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'217', N'1', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'217', N'2', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'218', N'0', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'218', N'1', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'218', N'2', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'219', N'0', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'219', N'1', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'219', N'2', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'22', N'0', N'A00002', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'22', N'1', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'220', N'0', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'220', N'1', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'220', N'2', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'221', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'221', N'1', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'221', N'2', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'222', N'0', N'C00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'222', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'222', N'2', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'223', N'0', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'223', N'1', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'223', N'2', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'224', N'0', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'224', N'1', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'224', N'2', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'225', N'0', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'225', N'1', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'225', N'2', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'226', N'0', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'226', N'1', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'226', N'2', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'227', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'227', N'1', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'227', N'2', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'228', N'0', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'228', N'1', N'A00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'228', N'2', N'A00003', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'229', N'0', N'A00004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'229', N'1', N'A00005', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'229', N'2', N'C00001', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'23', N'0', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'23', N'1', N'C00001', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'23', N'2', N'LM4029MC', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'230', N'0', N'C00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'230', N'1', N'C00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'230', N'2', N'C00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'231', N'0', N'C00005', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'231', N'1', N'C00006', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'231', N'2', N'C00007', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'232', N'0', N'C00008', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'232', N'1', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'232', N'2', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'233', N'0', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'233', N'1', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'233', N'2', N'I00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'234', N'0', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'234', N'1', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'234', N'2', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'235', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'235', N'1', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'235', N'2', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'236', N'0', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'236', N'1', N'I00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'236', N'2', N'I00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'237', N'0', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'237', N'1', N'LM4029', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'237', N'2', N'A00001', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'238', N'0', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'238', N'1', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'238', N'2', N'A00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'239', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'239', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'239', N'2', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'24', N'0', N'S10000', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'24', N'1', N'P10003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'24', N'2', N'P10004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'240', N'0', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'240', N'1', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'240', N'2', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'241', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'241', N'1', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'241', N'2', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'242', N'0', N'C00009', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'242', N'1', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'242', N'2', N'C00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'243', N'0', N'I00001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'243', N'1', N'I00002', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'243', N'2', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'244', N'0', N'I00004', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'244', N'1', N'I00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'244', N'2', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'245', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'245', N'1', N'I00008', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'245', N'2', N'I00009', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'246', N'0', N'P10001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'246', N'1', N'P10002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'247', N'0', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'248', N'0', N'P10001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'249', N'0', N'P10001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'249', N'1', N'P10002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'249', N'2', N'P10003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'25', N'0', N'A00006', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'25', N'1', N'B10000', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'25', N'2', N'A00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'25', N'3', N'A00003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'25', N'4', N'LM4029MC', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'250', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'250', N'1', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'250', N'2', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'251', N'0', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'251', N'1', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'251', N'2', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'252', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'252', N'1', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'252', N'2', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'253', N'0', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'253', N'1', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'253', N'2', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'254', N'0', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'254', N'1', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'254', N'2', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'255', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'255', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'255', N'2', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'256', N'0', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'256', N'1', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'256', N'2', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'257', N'0', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'257', N'1', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'257', N'2', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'258', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'258', N'1', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'258', N'2', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'259', N'0', N'C00009', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'259', N'1', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'259', N'2', N'C00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'26', N'0', N'A00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'26', N'1', N'A00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'26', N'2', N'A00003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'26', N'3', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'26', N'4', N'A00005', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'26', N'5', N'P10001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'26', N'6', N'P10002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'260', N'0', N'I00001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'260', N'1', N'I00002', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'260', N'2', N'I00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'261', N'0', N'I00004', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'261', N'1', N'I00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'261', N'2', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'262', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'262', N'1', N'I00008', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'262', N'2', N'I00009', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'263', N'0', N'I00007', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'264', N'0', N'I00008', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'264', N'1', N'A00003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'264', N'2', N'A00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'264', N'3', N'I00006', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'265', N'0', N'C00007', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'265', N'1', N'A00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'265', N'2', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'266', N'0', N'I00005', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'266', N'1', N'I00011', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'266', N'2', N'A00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'266', N'3', N'I00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'267', N'0', N'I00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'268', N'0', N'I00004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'268', N'1', N'LM4029D', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'268', N'2', N'P10001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'269', N'0', N'LM4029MC', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'27', N'0', N'A00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'27', N'1', N'A00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'27', N'2', N'A00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'27', N'3', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'27', N'4', N'P10004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'270', N'0', N'A00005', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'270', N'1', N'I00008', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'271', N'0', N'I00010', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'272', N'0', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'273', N'0', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'273', N'1', N'LM4029MC', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'274', N'0', N'P10004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'274', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'274', N'2', N'I00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'274', N'3', N'LM4029D', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'275', N'0', N'LM4029PH', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'275', N'1', N'I00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'276', N'0', N'C00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'276', N'1', N'A00005', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'276', N'2', N'A00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'277', N'0', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'278', N'0', N'LM4029', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'278', N'1', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'278', N'2', N'I00012', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'279', N'0', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'28', N'0', N'C00007', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'28', N'1', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'28', N'2', N'C00005', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'28', N'3', N'B10000', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'28', N'4', N'LM4029MC', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'28', N'5', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'280', N'0', N'C00009', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'280', N'1', N'LM4029ACA', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'280', N'2', N'I00011', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'280', N'3', N'LM4029', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'281', N'0', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'281', N'1', N'LM4029APCD', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'281', N'2', N'I00009', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'282', N'0', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'282', N'1', N'I00011', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'282', N'2', N'P10001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'282', N'3', N'I00006', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'283', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'284', N'0', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'285', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'285', N'1', N'LM4029PH', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'286', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'286', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'286', N'2', N'I00003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'286', N'3', N'LM4029MC', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'287', N'0', N'LM4029PS', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'287', N'1', N'I00011', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'287', N'2', N'I00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'287', N'3', N'LM4029APCD', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'288', N'0', N'C00007', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'288', N'1', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'288', N'2', N'I00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'288', N'3', N'I00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'289', N'0', N'LM4029PS', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'289', N'1', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'29', N'0', N'S10000', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'29', N'1', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'29', N'2', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'290', N'0', N'C00005', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'291', N'0', N'P10004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'292', N'0', N'I00004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'292', N'1', N'C00010', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'293', N'0', N'C00009', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'293', N'1', N'I00007', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'293', N'2', N'P10002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'294', N'0', N'LM4029ACA', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'294', N'1', N'A00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'295', N'0', N'I00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'295', N'1', N'I00005', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'296', N'0', N'P10004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'297', N'0', N'I00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'297', N'1', N'LM4029APCD', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'297', N'2', N'I00008', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'298', N'0', N'I00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'298', N'1', N'I00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'299', N'0', N'C00008', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'299', N'1', N'I00012', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'299', N'2', N'C00001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'299', N'3', N'LM4029MC', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'3', N'0', N'S10000', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'30', N'0', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'30', N'1', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'30', N'2', N'C00001', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'30', N'3', N'P10004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'30', N'4', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'300', N'0', N'P10004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'300', N'1', N'C00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'301', N'0', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'301', N'1', N'C00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'301', N'2', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'302', N'0', N'I00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'302', N'1', N'A00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'302', N'2', N'LM4029PH', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'302', N'3', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'303', N'0', N'LM4029PH', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'303', N'1', N'I00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'304', N'0', N'I00010', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'304', N'1', N'LM4029', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'304', N'2', N'C00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'305', N'0', N'I00012', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'305', N'1', N'LM4029MC', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'305', N'2', N'A00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'306', N'0', N'C00010', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'306', N'1', N'I00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'306', N'2', N'I00008', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'307', N'0', N'A00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'308', N'0', N'C00005', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'308', N'1', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'309', N'0', N'A00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'309', N'1', N'LM4029PH', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'31', N'0', N'A00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'31', N'1', N'A00003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'31', N'2', N'A00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'31', N'3', N'P10001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'310', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'310', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'310', N'2', N'I00003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'310', N'3', N'LM4029MC', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'311', N'0', N'A00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'311', N'1', N'A00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'311', N'2', N'LM4029', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'311', N'3', N'I00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'312', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'312', N'1', N'P10003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'312', N'2', N'P10001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'313', N'0', N'LM4029ACA', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'313', N'1', N'LM4029MC', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'314', N'0', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'315', N'0', N'A00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'315', N'1', N'C00011', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'315', N'2', N'LM4029MC', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'315', N'3', N'I00003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'316', N'0', N'P10004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'316', N'1', N'C00007', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'316', N'2', N'P10004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'316', N'3', N'C00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'317', N'0', N'I00010', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'317', N'1', N'C00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'317', N'2', N'C00006', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'317', N'3', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'318', N'0', N'I00006', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'318', N'1', N'LM4029PH', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'318', N'2', N'P10003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'319', N'0', N'I00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'319', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'319', N'2', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'319', N'3', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'32', N'0', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'32', N'1', N'A00005', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'32', N'2', N'A00006', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'32', N'3', N'S10000', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'32', N'4', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'320', N'0', N'C00004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'320', N'1', N'C00011', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'320', N'2', N'I00003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'320', N'3', N'A00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'321', N'0', N'LM4029SB', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'321', N'1', N'C00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'321', N'2', N'LM4029PH', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'321', N'3', N'LM4029PH', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'322', N'0', N'C00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'322', N'1', N'C00007', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'323', N'0', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'323', N'1', N'I00012', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'323', N'2', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'324', N'0', N'I00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'325', N'0', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'325', N'1', N'C00006', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'325', N'2', N'LM4029SB', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'325', N'3', N'I00009', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'326', N'0', N'C00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'326', N'1', N'C00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'327', N'0', N'C00011', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'328', N'0', N'A00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'328', N'1', N'C00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'329', N'0', N'I00004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'329', N'1', N'P10003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'329', N'2', N'I00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'33', N'0', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'33', N'1', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'33', N'2', N'P10003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'33', N'3', N'P10004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'33', N'4', N'B10000', CAST(150.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'330', N'0', N'I00007', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'331', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'332', N'0', N'LM4029', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'332', N'1', N'C00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'332', N'2', N'I00010', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'332', N'3', N'I00007', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'333', N'0', N'I00006', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'333', N'1', N'C00010', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'334', N'0', N'I00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'335', N'0', N'I00010', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'336', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'336', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'336', N'2', N'I00010', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'336', N'3', N'C00010', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'337', N'0', N'LM4029MC', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'338', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'339', N'0', N'P10001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'339', N'1', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'339', N'2', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'34', N'0', N'A00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'34', N'1', N'A00004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'34', N'2', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'34', N'3', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'340', N'0', N'C00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'340', N'1', N'C00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'341', N'0', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'341', N'1', N'I00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'341', N'2', N'A00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'342', N'0', N'LM4029APCD', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'342', N'1', N'A00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'342', N'2', N'C00004', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'343', N'0', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'343', N'1', N'A00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'343', N'2', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'344', N'0', N'I00012', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'344', N'1', N'LM4029ACA', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'344', N'2', N'I00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'345', N'0', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'345', N'1', N'A00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'345', N'2', N'C00010', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'345', N'3', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'346', N'0', N'C00009', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'346', N'1', N'LM4029ACA', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'346', N'2', N'I00011', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'346', N'3', N'LM4029', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'347', N'0', N'C00003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'348', N'0', N'I00006', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'348', N'1', N'I00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'348', N'2', N'C00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'349', N'0', N'C00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'349', N'1', N'I00012', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'35', N'0', N'S10000', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'35', N'1', N'P10003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'35', N'2', N'P10004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'35', N'3', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'35', N'4', N'A00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'350', N'0', N'I00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'350', N'1', N'C00006', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'351', N'0', N'C00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'351', N'1', N'I00001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'352', N'0', N'I00007', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'353', N'0', N'A00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'353', N'1', N'I00003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'354', N'0', N'LM4029ACA', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'355', N'0', N'C00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'355', N'1', N'LM4029PH', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'356', N'0', N'I00011', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'356', N'1', N'LM4029APCD', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'357', N'0', N'MRP_Item1', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'358', N'0', N'MRP_Item1', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'359', N'0', N'MRP_Item2', CAST(150.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'36', N'0', N'B10000', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'36', N'1', N'LM4029MC', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'36', N'2', N'A00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'360', N'0', N'MRP_Item3', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'361', N'0', N'MRP_Item4', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'362', N'0', N'MRP_BOM', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'363', N'0', N'A00002', CAST(10.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'363', N'1', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'364', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'364', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'365', N'0', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'366', N'0', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'366', N'1', N'I00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'366', N'2', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'366', N'3', N'LM4029D', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'367', N'0', N'P10001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'367', N'1', N'LM4029SB', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'368', N'0', N'I00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'369', N'0', N'C00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'37', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'37', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'37', N'2', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'37', N'3', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'370', N'0', N'I00005', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'370', N'1', N'C00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'370', N'2', N'P10004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'371', N'0', N'I00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'371', N'1', N'C00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'371', N'2', N'C00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'371', N'3', N'LM4029D', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'372', N'0', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'372', N'1', N'I00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'372', N'2', N'LM4029PH', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'372', N'3', N'I00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'373', N'0', N'I00009', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'373', N'1', N'I00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'373', N'2', N'I00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'374', N'0', N'LM4029MC', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'374', N'1', N'I00012', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'375', N'0', N'LM4029SB', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'376', N'0', N'C00009', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'376', N'1', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'376', N'2', N'LM4029MC', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'376', N'3', N'LM4029D', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'377', N'0', N'P10002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'378', N'0', N'I00006', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'378', N'1', N'C00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'378', N'2', N'C00007', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'379', N'0', N'LM4029ACA', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'379', N'1', N'C00008', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'379', N'2', N'A00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'38', N'0', N'P10001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'38', N'1', N'P10003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'38', N'2', N'LM4029MC', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'380', N'0', N'LM4029MC', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'380', N'1', N'A00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'380', N'2', N'I00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'381', N'0', N'I00008', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'382', N'0', N'P10003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'382', N'1', N'LM4029PH', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'382', N'2', N'LM4029SB', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'382', N'3', N'I00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'383', N'0', N'C00009', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'383', N'1', N'LM4029MC', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'383', N'2', N'I00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'384', N'0', N'LM4029ACA', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'385', N'0', N'I00007', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'385', N'1', N'P10001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'386', N'0', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'386', N'1', N'LM4029MC', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'386', N'2', N'I00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'386', N'3', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'387', N'0', N'LM4029APCD', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'387', N'1', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'387', N'2', N'I00008', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'388', N'0', N'C00009', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'388', N'1', N'C00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'388', N'2', N'C00007', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'388', N'3', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'389', N'0', N'MRP_Item3', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'389', N'1', N'C00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'389', N'2', N'Z00001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'389', N'3', N'LM4029APCD', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'39', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'39', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'39', N'2', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'39', N'3', N'B10000', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'39', N'4', N'LM4029MC', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'390', N'0', N'C00008', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'390', N'1', N'I00008', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'391', N'0', N'LM4029D', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'391', N'1', N'I00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'391', N'2', N'A00005', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'391', N'3', N'MRP_Item5', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'392', N'0', N'I00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'392', N'1', N'MRP_Child2', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'392', N'2', N'P10002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'393', N'0', N'I00006', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'393', N'1', N'C00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'393', N'2', N'A00005', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'393', N'3', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'394', N'0', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'394', N'1', N'C00006', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'394', N'2', N'LM4029SB', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'395', N'0', N'MRP_Item5', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'396', N'0', N'LM4029D', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'397', N'0', N'C00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'397', N'1', N'MRP_Child1', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'398', N'0', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'398', N'1', N'MRP_Item5', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'398', N'2', N'I00010', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'399', N'0', N'I00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'399', N'1', N'I00013', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'399', N'2', N'LM4029D', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'399', N'3', N'C00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'4', N'0', N'C00001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'4', N'1', N'A00003', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'4', N'2', N'LM4029MC', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'40', N'0', N'S10000', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'40', N'1', N'A00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'40', N'2', N'P10004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'400', N'0', N'P10004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'400', N'1', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'400', N'2', N'I00001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'401', N'0', N'C00008', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'401', N'1', N'C00004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'402', N'0', N'I00012', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'402', N'1', N'A00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'402', N'2', N'MRP_Child1', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'403', N'0', N'C00014', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'403', N'1', N'LM4029', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'404', N'0', N'C00008', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'404', N'1', N'C00002', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'404', N'2', N'C00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'404', N'3', N'I00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'405', N'0', N'C00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'405', N'1', N'I00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'405', N'2', N'C00006', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'405', N'3', N'P20001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'406', N'0', N'A00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'406', N'1', N'C00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'406', N'2', N'LM4029PS', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'406', N'3', N'I00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'407', N'0', N'MRP_Item4', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'407', N'1', N'C00004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'407', N'2', N'C00013', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'408', N'0', N'I00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'408', N'1', N'MRP_Grandchild', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'409', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'409', N'1', N'C00003', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'409', N'2', N'LM4029MC', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'41', N'0', N'A00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'41', N'1', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'41', N'2', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'410', N'0', N'LM4029MC', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'410', N'1', N'P20001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'411', N'0', N'C00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'412', N'0', N'I00006', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'413', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'413', N'1', N'I00011', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'413', N'2', N'MRP_Item2', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'413', N'3', N'C00008', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'414', N'0', N'Z00001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'414', N'1', N'C00010', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'415', N'0', N'D00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'415', N'1', N'C00010', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'415', N'2', N'C00014', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'415', N'3', N'P10002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'416', N'0', N'I00013', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'416', N'1', N'LM4029PH', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'416', N'2', N'P20001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'417', N'0', N'I00006', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'417', N'1', N'P10003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'417', N'2', N'LM4029', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'417', N'3', N'A00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'418', N'0', N'LM4029APCD', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'418', N'1', N'LM4029PH', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'418', N'2', N'C00010', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'419', N'0', N'MRP_Grandchild', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'419', N'1', N'C00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'419', N'2', N'I00012', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'42', N'0', N'A00001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'42', N'1', N'A00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'42', N'2', N'A00003', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'42', N'3', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'420', N'0', N'MRP_Item2', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'420', N'1', N'I00013', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'420', N'2', N'MRP_Item3', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'420', N'3', N'C00009', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'421', N'0', N'LM4029APCD', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'421', N'1', N'LM4029APCD', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'421', N'2', N'I00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'421', N'3', N'MRP_Child2', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'422', N'0', N'C00013', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'422', N'1', N'MRP_Item5', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'423', N'0', N'P10001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'424', N'0', N'LM4029PS', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'424', N'1', N'P20001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'424', N'2', N'D00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'425', N'0', N'I00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'425', N'1', N'I00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'425', N'2', N'I00010', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'426', N'0', N'I00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'427', N'0', N'C00011', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'427', N'1', N'C00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'428', N'0', N'LM4029PH', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'428', N'1', N'LM4029MC', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'428', N'2', N'C00007', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'428', N'3', N'I00007', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'429', N'0', N'MRP_Grandchild', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'43', N'0', N'A00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'43', N'1', N'A00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'43', N'2', N'B10000', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'43', N'3', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'43', N'4', N'S10000', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'430', N'0', N'P10004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'430', N'1', N'C00012', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'430', N'2', N'MRP_BOM', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'431', N'0', N'P10003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'432', N'0', N'A00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'433', N'0', N'C00014', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'434', N'0', N'MRP_Child2', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'434', N'1', N'LM4029D', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'434', N'2', N'LM4029PS', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'435', N'0', N'MRP_Item2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'435', N'1', N'I00010', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'435', N'2', N'Z00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'436', N'0', N'Z00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'436', N'1', N'I00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'437', N'0', N'C00009', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'437', N'1', N'I00009', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'438', N'0', N'C00013', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'438', N'1', N'I00006', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'438', N'2', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'438', N'3', N'C00010', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'439', N'0', N'MRP_Item1', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'439', N'1', N'I00011', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'439', N'2', N'A00004', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'439', N'3', N'I00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'44', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'44', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'44', N'2', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'44', N'3', N'P10002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'440', N'0', N'LM4029PH', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'440', N'1', N'MRP_BOM', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'440', N'2', N'I00013', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'440', N'3', N'MRP_Item5', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'441', N'0', N'C00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'442', N'0', N'MRP_Child1', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'443', N'0', N'MRP_Child2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'444', N'0', N'C00006', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'445', N'0', N'I00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'445', N'1', N'I00013', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'446', N'0', N'LM4029SB', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'446', N'1', N'D00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'447', N'0', N'C00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'447', N'1', N'LM4029SB', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'447', N'2', N'I00006', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'448', N'0', N'C00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'448', N'1', N'A00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'449', N'0', N'LM4029PH', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'45', N'0', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'45', N'1', N'A00005', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'45', N'2', N'A00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'450', N'0', N'MRP_Grandchild', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'450', N'1', N'D00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'450', N'2', N'MRP_Child2', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'451', N'0', N'C00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'451', N'1', N'P20001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'451', N'2', N'LM4029PS', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'451', N'3', N'I00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'452', N'0', N'A00003', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'452', N'1', N'LM4029APCD', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'452', N'2', N'D00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'452', N'3', N'I00013', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'453', N'0', N'LM4029PS', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'453', N'1', N'I00012', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'454', N'0', N'C00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'454', N'1', N'MRP_Item2', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'455', N'0', N'MRP_Child2', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'456', N'0', N'A00001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'456', N'1', N'I00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'456', N'2', N'LM4029', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'457', N'0', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'457', N'1', N'P20001', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'457', N'2', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'457', N'3', N'I00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'458', N'0', N'C00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'458', N'1', N'MRP_Child1', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'458', N'2', N'P20001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'459', N'0', N'I00009', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'459', N'1', N'I00008', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'459', N'2', N'C00013', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'46', N'0', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'46', N'1', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'46', N'2', N'P10003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'46', N'3', N'P10004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'460', N'0', N'LM4029APCD', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'460', N'1', N'P20001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'461', N'0', N'P10003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'461', N'1', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'462', N'0', N'MRP_Item1', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'463', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'463', N'1', N'C00011', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'464', N'0', N'I00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'464', N'1', N'I00008', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'464', N'2', N'I00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'464', N'3', N'I00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'465', N'0', N'A00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'465', N'1', N'P10001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'465', N'2', N'LM4029APCD', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'465', N'3', N'C00004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'466', N'0', N'MRP_Grandchild', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'466', N'1', N'LM4029', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'466', N'2', N'LM4029MC', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'467', N'0', N'P10004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'467', N'1', N'MRP_Item3', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'468', N'0', N'I00008', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'469', N'0', N'LM4029', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'469', N'1', N'C00003', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'469', N'2', N'I00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'47', N'0', N'S10000', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'470', N'0', N'D00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'470', N'1', N'C00009', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'470', N'2', N'A00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'470', N'3', N'I00012', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'471', N'0', N'I00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'471', N'1', N'LM4029APCD', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'471', N'2', N'I00012', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'472', N'0', N'LM4029SB', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'473', N'0', N'I00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'473', N'1', N'I00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'473', N'2', N'I00010', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'474', N'0', N'C00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'475', N'0', N'I00010', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'475', N'1', N'LM4029PS', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'475', N'2', N'D00001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'475', N'3', N'MRP_Item1', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'476', N'0', N'I00008', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'476', N'1', N'P10001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'476', N'2', N'MRP_Item2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'476', N'3', N'MRP_Item5', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'477', N'0', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'477', N'1', N'MRP_Item4', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'477', N'2', N'LM4029SB', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'478', N'0', N'C00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'478', N'1', N'MRP_Child1', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'478', N'2', N'C00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'478', N'3', N'P10001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'479', N'0', N'C00009', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'479', N'1', N'C00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'479', N'2', N'C00008', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'479', N'3', N'MRP_Item1', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'48', N'0', N'B10000', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'480', N'0', N'C00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'481', N'0', N'C00003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'481', N'1', N'I00013', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'481', N'2', N'C00008', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'482', N'0', N'C00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'482', N'1', N'LM4029PH', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'483', N'0', N'P20002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'483', N'1', N'MRP_Grandchild', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'483', N'2', N'MRP_Grandchild', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'483', N'3', N'P10001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'484', N'0', N'MRP_Child2', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'484', N'1', N'LM4029PH', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'485', N'0', N'LM4029PH', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'486', N'0', N'I00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'486', N'1', N'I00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'487', N'0', N'P20001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'487', N'1', N'MRP_Item4', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'487', N'2', N'P10001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'487', N'3', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'488', N'0', N'A00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'489', N'0', N'LM4029SB', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'489', N'1', N'Z00001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'489', N'2', N'MRP_Item2', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'489', N'3', N'C00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'49', N'0', N'C00008', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'49', N'1', N'A00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'49', N'2', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'49', N'3', N'A00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'490', N'0', N'C00012', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'491', N'0', N'I00011', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'492', N'0', N'I00010', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'492', N'1', N'C00011', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'492', N'2', N'MRP_Item1', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'493', N'0', N'I00006', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'493', N'1', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'494', N'0', N'A00005', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'494', N'1', N'I00006', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'494', N'2', N'D00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'494', N'3', N'I00006', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'495', N'0', N'D00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'495', N'1', N'Z00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'495', N'2', N'C00007', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'495', N'3', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'496', N'0', N'P10004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'496', N'1', N'MRP_Child1', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'496', N'2', N'MRP_Child1', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'496', N'3', N'MRP_Item4', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'497', N'0', N'C00003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'498', N'0', N'MRP_Item3', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'499', N'0', N'MRP_Item4', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'5', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'5', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'5', N'2', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'5', N'3', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'5', N'4', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'5', N'5', N'A00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'5', N'6', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'50', N'0', N'P10003', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'50', N'1', N'P10004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'500', N'0', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'501', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'501', N'1', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'502', N'0', N'C00009', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'502', N'1', N'C00003', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'503', N'0', N'Z00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'504', N'0', N'MRP_Item4', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'505', N'0', N'C00007', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'505', N'1', N'C00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'506', N'0', N'LM4029ACA', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'506', N'1', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'507', N'0', N'LM4029ACA', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'507', N'1', N'MRP_Item4', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'508', N'0', N'C00006', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'508', N'1', N'C00014', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'509', N'0', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'509', N'1', N'Z00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'51', N'0', N'P10002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'51', N'1', N'A00003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'510', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'511', N'0', N'LM4029SB', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'511', N'1', N'MRP_Child2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'512', N'0', N'P20002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'513', N'0', N'LM4029', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'514', N'0', N'I00013', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'515', N'0', N'MRP_Child1', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'515', N'1', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'516', N'0', N'C00009', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'517', N'0', N'C00009', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'517', N'1', N'P10001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'518', N'0', N'LM4029ACA', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'518', N'1', N'I00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'519', N'0', N'MRP_Item5', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'519', N'1', N'P10002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'52', N'0', N'P10003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'52', N'1', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'52', N'2', N'P10004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'52', N'3', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'520', N'0', N'MRP_Grandchild', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'521', N'0', N'I00013', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'521', N'1', N'A00003', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'522', N'0', N'LM4029MC', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'523', N'0', N'LM4029SB', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'523', N'1', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'524', N'0', N'MRP_Item4', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'525', N'0', N'LM4029SB', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'526', N'0', N'P10004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'527', N'0', N'LM4029PS', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'527', N'1', N'I00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'528', N'0', N'C00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'529', N'0', N'I00013', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'529', N'1', N'D00002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'53', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'53', N'1', N'A00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'53', N'2', N'A00003', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'53', N'3', N'A00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'53', N'4', N'A00005', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'530', N'0', N'I00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'530', N'1', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'531', N'0', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'531', N'1', N'A00005', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'532', N'0', N'I00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'533', N'0', N'I00009', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'534', N'0', N'I00008', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'534', N'1', N'LM4029MC', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'535', N'0', N'I00005', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'535', N'1', N'I00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'536', N'0', N'A00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'537', N'0', N'I00007', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'538', N'0', N'I00011', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'538', N'1', N'Z00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'539', N'0', N'LM4029PH', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'54', N'0', N'A00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'54', N'1', N'B10000', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'54', N'2', N'S10000', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'54', N'3', N'P10004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'540', N'0', N'C00001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'541', N'0', N'C00003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'541', N'1', N'Z00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'542', N'0', N'Z00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'542', N'1', N'LM4029PS', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'543', N'0', N'I00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'543', N'1', N'A00005', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'544', N'0', N'I00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'544', N'1', N'A00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'545', N'0', N'MRP_Child2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'545', N'1', N'C00013', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'546', N'0', N'MRP_Child2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'547', N'0', N'C00004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'547', N'1', N'C00013', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'548', N'0', N'P10002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'548', N'1', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'549', N'0', N'A00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'55', N'0', N'P10003', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'55', N'1', N'LM4029MC', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'55', N'2', N'B10000', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'550', N'0', N'C00009', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'551', N'0', N'MRP_Item3', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'552', N'0', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'552', N'1', N'A00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'553', N'0', N'MRP_Item1', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'553', N'1', N'LM4029', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'554', N'0', N'P20002', CAST(10.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'554', N'1', N'C00012', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'555', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'556', N'0', N'D00002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'556', N'1', N'A00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'557', N'0', N'LM4029D', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'557', N'1', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'558', N'0', N'P10003', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'558', N'1', N'C00012', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'559', N'0', N'LM4029D', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'56', N'0', N'C00009', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'56', N'1', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'56', N'2', N'C00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'56', N'3', N'C00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'560', N'0', N'I00012', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'561', N'0', N'LM4029SB', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'562', N'0', N'C00014', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'563', N'0', N'I00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'564', N'0', N'LM4029APCD', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'564', N'1', N'LM4029PS', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'565', N'0', N'Z00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'565', N'1', N'P10001', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'566', N'0', N'C00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'567', N'0', N'D00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'568', N'0', N'A00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'569', N'0', N'P10004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'57', N'0', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'57', N'1', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'57', N'2', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'57', N'3', N'P10004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'570', N'0', N'MRP_Child1', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'570', N'1', N'C00012', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'571', N'0', N'C00014', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'572', N'0', N'MRP_Item2', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'572', N'1', N'P10001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'573', N'0', N'LM4029SB', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'573', N'1', N'I00007', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'574', N'0', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'574', N'1', N'Z00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'575', N'0', N'P20002', CAST(3.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'575', N'1', N'C00008', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'576', N'0', N'A00001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'577', N'0', N'P10003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'578', N'0', N'A00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'579', N'0', N'C00014', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'58', N'0', N'S10000', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'580', N'0', N'LM4029SB', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'580', N'1', N'C00010', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'581', N'0', N'C00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'582', N'0', N'MRP_Item1', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'583', N'0', N'I00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'583', N'1', N'C00005', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'584', N'0', N'LM4029D', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'584', N'1', N'LM4029APCD', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'585', N'0', N'MRP_Item5', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'585', N'1', N'I00008', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'586', N'0', N'C00014', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'587', N'0', N'C00003', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'588', N'0', N'I00011', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'588', N'1', N'MRP_Item4', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'589', N'0', N'LM4029ACA', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'59', N'0', N'A00001', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'59', N'1', N'A00002', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'59', N'2', N'A00003', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'59', N'3', N'A00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'59', N'4', N'A00005', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'59', N'5', N'A00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'590', N'0', N'C00013', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'590', N'1', N'LM4029ACA', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'591', N'0', N'C00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'592', N'0', N'MRP_Child1', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'592', N'1', N'C00014', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'593', N'0', N'MRP_Child1', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'594', N'0', N'C00014', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'594', N'1', N'Z00001', CAST(8.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'595', N'0', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'595', N'1', N'I00011', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'596', N'0', N'P10001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'596', N'1', N'Z00001', CAST(1.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'597', N'0', N'I00011', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'598', N'0', N'C00008', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'599', N'0', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'6', N'0', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'6', N'1', N'C00010', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'6', N'2', N'C00011', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'6', N'3', N'C00008', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'6', N'4', N'C00009', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'60', N'0', N'B10000', CAST(250.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'600', N'0', N'MRP_Item2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'600', N'1', N'C00003', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'601', N'0', N'LM4029MC', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'601', N'1', N'I00005', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'602', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'602', N'1', N'P20001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'603', N'0', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'603', N'1', N'MRP_Item1', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'604', N'0', N'C00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'604', N'1', N'A00003', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'605', N'0', N'LM4029SB', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'606', N'0', N'I00004', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'606', N'1', N'C00006', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'607', N'0', N'LM4029SB', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'607', N'1', N'I00008', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'608', N'0', N'C00007', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'608', N'1', N'MRP_Item3', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'609', N'0', N'MRP_BOM', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'609', N'1', N'Z00001', CAST(5.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'61', N'0', N'S10000', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'610', N'0', N'MRP_Child1', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'611', N'0', N'C00013', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'612', N'0', N'I00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'613', N'0', N'C00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'614', N'0', N'MRP_Child2', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'615', N'0', N'I00005', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'615', N'1', N'P10001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'616', N'0', N'MRP_Item2', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'617', N'0', N'C00011', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'617', N'1', N'LM4029PH', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'618', N'0', N'I00004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'619', N'0', N'I00009', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'62', N'0', N'C00001', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'62', N'1', N'LM4029MC', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'620', N'0', N'I00010', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'620', N'1', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'621', N'0', N'Z00002', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'621', N'1', N'C00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'622', N'0', N'D00002', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'622', N'1', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'623', N'0', N'C00007', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'624', N'0', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'625', N'0', N'LM4029MC', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'625', N'1', N'LM4029SB', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'626', N'0', N'C00008', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'627', N'0', N'I00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'628', N'0', N'A00005', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'628', N'1', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'629', N'0', N'MRP_BOM', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'629', N'1', N'I00007', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'63', N'0', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'63', N'1', N'A00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'63', N'2', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'63', N'3', N'A00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'63', N'4', N'A00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'63', N'5', N'P10001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'63', N'6', N'P10002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'630', N'0', N'P10003', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'630', N'1', N'I00008', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'631', N'0', N'C00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'631', N'1', N'MRP_Item2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'632', N'0', N'P20001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'632', N'1', N'I00006', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'633', N'0', N'C00007', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'634', N'0', N'LM4029ACA', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'634', N'1', N'D00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'635', N'0', N'LM4029MC', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'635', N'1', N'LM4029D', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'636', N'0', N'I00011', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'636', N'1', N'MRP_Grandchild', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'637', N'0', N'MRP_Item1', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'637', N'1', N'C00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'638', N'0', N'I00006', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'638', N'1', N'A00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'639', N'0', N'A00004', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'64', N'0', N'A00002', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'64', N'1', N'A00001', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'640', N'0', N'MRP_BOM', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'641', N'0', N'MRP_Item2', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'641', N'1', N'P10003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'642', N'0', N'LM4029APCD', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'642', N'1', N'I00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'643', N'0', N'MRP_BOM', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'644', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'644', N'1', N'I00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'645', N'0', N'LM4029MC', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'645', N'1', N'LM4029PS', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'646', N'0', N'C00005', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'647', N'0', N'I00013', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'647', N'1', N'D00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'648', N'0', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'648', N'1', N'LM4029PH', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'649', N'0', N'C00005', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'649', N'1', N'C00014', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'65', N'0', N'A00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'65', N'1', N'A00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'65', N'2', N'A00005', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'65', N'3', N'A00006', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'65', N'4', N'P10003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'65', N'5', N'P10004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'650', N'0', N'D00001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'651', N'0', N'C00014', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'651', N'1', N'C00012', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'652', N'0', N'LM4029PH', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'652', N'1', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'653', N'0', N'MRP_BOM', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'654', N'0', N'I00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'654', N'1', N'I00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'655', N'0', N'I00008', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'655', N'1', N'MRP_BOM', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'656', N'0', N'P10003', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'656', N'1', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'657', N'0', N'LM4029D', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'657', N'1', N'I00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'658', N'0', N'C00007', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'659', N'0', N'MRP_Grandchild', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'66', N'0', N'C00002', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'66', N'1', N'C00004', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'66', N'2', N'C00005', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'66', N'3', N'C00008', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'66', N'4', N'C00009', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'66', N'5', N'C00010', CAST(25.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'660', N'0', N'I00006', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'660', N'1', N'Z00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'661', N'0', N'I00001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'661', N'1', N'I00013', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'662', N'0', N'C00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'663', N'0', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'664', N'0', N'A00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'664', N'1', N'LM4029SB', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'665', N'0', N'MRP_Item3', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'666', N'0', N'D00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'666', N'1', N'C00014', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'667', N'0', N'P20002', CAST(1.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'668', N'0', N'LM4029SB', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'669', N'0', N'MRP_Item1', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'67', N'0', N'A00001', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'67', N'1', N'A00002', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'67', N'2', N'A00005', CAST(38.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'67', N'3', N'A00006', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'67', N'4', N'P10001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'67', N'5', N'P10002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'670', N'0', N'MRP_Item1', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'671', N'0', N'I00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'671', N'1', N'LM4029', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'672', N'0', N'C00010', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'673', N'0', N'P10004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'673', N'1', N'MRP_Item1', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'674', N'0', N'I00013', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'674', N'1', N'P10002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'675', N'0', N'A00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'676', N'0', N'A00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'677', N'0', N'I00001', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'678', N'0', N'C00005', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'678', N'1', N'C00003', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'679', N'0', N'I00012', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'68', N'0', N'B10000', CAST(400.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'680', N'0', N'I00009', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'680', N'1', N'Z00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'681', N'0', N'MRP_Child1', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'682', N'0', N'MRP_BOM', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'683', N'0', N'C00007', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'684', N'0', N'I00011', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'684', N'1', N'C00012', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'685', N'0', N'I00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'686', N'0', N'MRP_Item4', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'686', N'1', N'P10001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'687', N'0', N'I00013', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'687', N'1', N'MRP_Child1', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'688', N'0', N'D00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'689', N'0', N'C00007', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'689', N'1', N'P10001', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'69', N'0', N'A00001', CAST(21.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'69', N'1', N'A00002', CAST(18.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'69', N'2', N'A00003', CAST(21.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'69', N'3', N'LM4029MC', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'690', N'0', N'D00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'690', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'691', N'0', N'LM4029MC', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'692', N'0', N'C00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'692', N'1', N'Z00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'693', N'0', N'P10003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'694', N'0', N'LM4029ACA', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'695', N'0', N'C00005', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'696', N'0', N'P10002', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'696', N'1', N'LM4029MC', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'697', N'0', N'I00005', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'697', N'1', N'A00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'698', N'0', N'D00001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'699', N'0', N'C00006', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'7', N'0', N'A00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'7', N'1', N'A00003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'7', N'2', N'P10002', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'70', N'0', N'S10000', CAST(40.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'70', N'1', N'P10003', CAST(25.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'70', N'2', N'P10004', CAST(19.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'700', N'0', N'C00010', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'700', N'1', N'P20001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'701', N'0', N'A00002', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'702', N'0', N'A00005', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'702', N'1', N'I00008', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'703', N'0', N'MRP_Item2', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'703', N'1', N'MRP_Item2', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'704', N'0', N'MRP_Item3', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'705', N'0', N'A00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'706', N'0', N'I00008', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'707', N'0', N'LM4029PS', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'707', N'1', N'LM4029PH', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'708', N'0', N'LM4029SB', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'708', N'1', N'P20001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'709', N'0', N'MRP_Item3', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'0', N'C00001', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'1', N'C00002', CAST(26.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'10', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'2', N'C00003', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'3', N'C00004', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'4', N'C00005', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'5', N'C00006', CAST(17.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'6', N'C00007', CAST(33.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'7', N'C00008', CAST(23.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'8', N'C00009', CAST(22.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'71', N'9', N'C00010', CAST(21.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'710', N'0', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'711', N'0', N'I00012', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'711', N'1', N'D00002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'712', N'0', N'MRP_Grandchild', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'712', N'1', N'I00008', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'713', N'0', N'I00007', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'714', N'0', N'C00012', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'714', N'1', N'MRP_Child1', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'714', N'2', N'I00003', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'715', N'0', N'C00004', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'715', N'1', N'D00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'715', N'2', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'716', N'0', N'LM4029', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'716', N'1', N'P10001', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'716', N'2', N'A00001', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'717', N'0', N'I00011', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'717', N'1', N'C00009', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'717', N'2', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'717', N'3', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'718', N'0', N'LM4029SB', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'719', N'0', N'C00006', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'72', N'0', N'B10000', CAST(400.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'72', N'1', N'A00001', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'72', N'2', N'A00005', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'72', N'3', N'LM4029MC', CAST(100.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'720', N'0', N'C00009', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'721', N'0', N'I00003', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'722', N'0', N'P10004', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'722', N'1', N'I00011', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'722', N'2', N'MRP_BOM', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'723', N'0', N'C00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'724', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'724', N'1', N'MRP_BOM', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'724', N'2', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'724', N'3', N'MRP_Item5', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'725', N'0', N'C00012', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'725', N'1', N'I00007', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'725', N'2', N'I00011', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'725', N'3', N'C00002', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'726', N'0', N'C00011', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'726', N'1', N'I00002', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'726', N'2', N'LM4029SB', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'726', N'3', N'MRP_Item5', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'727', N'0', N'LM4029PS', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'727', N'1', N'A00003', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'727', N'2', N'LM4029D', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'728', N'0', N'I00009', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'728', N'1', N'C00012', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'728', N'2', N'C00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'728', N'3', N'A00005', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'729', N'0', N'C00002', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'729', N'1', N'C00009', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'729', N'2', N'C00002', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'729', N'3', N'C00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'73', N'0', N'A00001', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'73', N'1', N'A00002', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'73', N'2', N'A00004', CAST(27.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'730', N'0', N'I00011', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'731', N'0', N'A00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'731', N'1', N'MRP_Item1', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'732', N'0', N'C00012', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'732', N'1', N'C00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'732', N'2', N'A00004', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'733', N'0', N'I00013', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'734', N'0', N'MRP_Child1', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'735', N'0', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'735', N'1', N'I00008', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'735', N'2', N'P10004', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'735', N'3', N'I00013', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'736', N'0', N'A00003', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'737', N'0', N'I00003', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'737', N'1', N'I00001', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'737', N'2', N'C00006', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'738', N'0', N'C00001', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'738', N'1', N'C00008', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'738', N'2', N'C00002', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'738', N'3', N'C00004', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'739', N'0', N'I00011', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'74', N'0', N'A00005', CAST(25.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'74', N'1', N'A00006', CAST(31.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'74', N'2', N'C00002', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'74', N'3', N'C00004', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'74', N'4', N'C00007', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'74', N'5', N'S10000', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'740', N'0', N'A00003', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'740', N'1', N'MRP_Item1', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'741', N'0', N'A00003', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'741', N'1', N'P10001', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'741', N'2', N'D00001', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'741', N'3', N'MRP_Item4', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'742', N'0', N'P10002', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'742', N'1', N'A00003', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'743', N'0', N'P10001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'743', N'1', N'C00009', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'743', N'2', N'MRP_Item3', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'743', N'3', N'LM4029', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'744', N'0', N'I00012', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'744', N'1', N'I00010', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'744', N'2', N'D00001', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'745', N'0', N'I00011', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'746', N'0', N'MRP_Child1', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'746', N'1', N'P10002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'747', N'0', N'C00006', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'747', N'1', N'I00011', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'747', N'2', N'MRP_Item3', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'747', N'3', N'I00013', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'748', N'0', N'C00005', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'748', N'1', N'C00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'748', N'2', N'P20001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'749', N'0', N'C00001', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'749', N'1', N'C00008', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'75', N'0', N'P10001', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'75', N'1', N'P10002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'75', N'2', N'P10003', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'75', N'3', N'P10004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'750', N'0', N'I00006', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'751', N'0', N'I00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'752', N'0', N'C00009', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'752', N'1', N'Z00002', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'753', N'0', N'MRP_Item1', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'753', N'1', N'MRP_Item4', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'753', N'2', N'I00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'753', N'3', N'C00004', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'754', N'0', N'D00001', CAST(10.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'755', N'0', N'MRP_Child1', CAST(9.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'755', N'1', N'C00001', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'756', N'0', N'C00011', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'756', N'1', N'C00008', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'756', N'2', N'MRP_Child1', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'757', N'0', N'I00003', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'757', N'1', N'MRP_Item5', CAST(9.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'758', N'0', N'I00007', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'758', N'1', N'MRP_Item1', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'758', N'2', N'P10004', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'759', N'0', N'C00004', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'759', N'1', N'MRP_Item2', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'759', N'2', N'I00013', CAST(9.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'76', N'0', N'A00001', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'76', N'1', N'A00002', CAST(30.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'760', N'0', N'C00005', CAST(12.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'761', N'0', N'MRP_Child2', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'761', N'1', N'LM4029ACA', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'761', N'2', N'P10002', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'762', N'0', N'P10003', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'762', N'1', N'I00006', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'762', N'2', N'P10002', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'762', N'3', N'C00012', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'763', N'0', N'I00012', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'763', N'1', N'A00003', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'763', N'2', N'Z00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'764', N'0', N'I00011', CAST(7.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'764', N'1', N'C00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'765', N'0', N'C00007', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'766', N'0', N'C00014', CAST(10.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'766', N'1', N'I00008', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'766', N'2', N'C00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'767', N'0', N'A00002', CAST(13.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'768', N'0', N'LM4029APCD', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'768', N'1', N'C00007', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'769', N'0', N'P10004', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'769', N'1', N'A00003', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'769', N'2', N'I00001', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'77', N'0', N'A00005', CAST(25.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'77', N'1', N'A00006', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'77', N'2', N'LM4029MC', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'770', N'0', N'P20002', CAST(9.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'770', N'1', N'C00006', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'771', N'0', N'LM4029', CAST(15.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'771', N'1', N'A00005', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'771', N'2', N'A00002', CAST(4.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'772', N'0', N'I00005', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'773', N'0', N'P10004', CAST(7.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'773', N'1', N'P20002', CAST(10.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'773', N'2', N'A00005', CAST(1.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'773', N'3', N'I00003', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'774', N'0', N'D00001', CAST(9.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'774', N'1', N'I00011', CAST(11.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'774', N'2', N'LM4029APCD', CAST(6.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'775', N'0', N'MRP_Item3', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'776', N'0', N'MRP_Child2', CAST(2.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'776', N'1', N'MRP_Item3', CAST(2.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'776', N'2', N'I00003', CAST(14.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'776', N'3', N'C00002', CAST(3.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'777', N'0', N'A00005', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'778', N'0', N'P10001', CAST(4.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'778', N'1', N'MRP_Child2', CAST(7.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'778', N'2', N'I00009', CAST(6.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'779', N'0', N'MRP_Grandchild', CAST(13.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'78', N'0', N'S10000', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'78', N'1', N'P10003', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'78', N'2', N'P10004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'780', N'0', N'MRP_Item2', CAST(15.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'781', N'0', N'P10002', CAST(9.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'781', N'1', N'A00002', CAST(15.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'781', N'2', N'D00001', CAST(13.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'781', N'3', N'I00008', CAST(14.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'782', N'0', N'LM4029', CAST(12.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'783', N'0', N'C00006', CAST(3.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'783', N'1', N'LM4029PH', CAST(14.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'784', N'0', N'I00004', CAST(12.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'784', N'1', N'I00008', CAST(12.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'785', N'0', N'LM4029PH', CAST(12.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'785', N'1', N'P20002', CAST(1.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'785', N'2', N'MRP_Item3', CAST(6.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'785', N'3', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'786', N'0', N'A00005', CAST(14.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'786', N'1', N'I00012', CAST(15.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'786', N'2', N'P10002', CAST(9.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'787', N'0', N'MRP_BOM', CAST(2.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'788', N'0', N'A00004', CAST(6.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'789', N'0', N'MRP_Child1', CAST(12.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'789', N'1', N'C00003', CAST(1.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'79', N'0', N'A00001', CAST(40.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'79', N'1', N'A00002', CAST(40.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'79', N'2', N'A00003', CAST(40.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'79', N'3', N'A00004', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'79', N'4', N'A00005', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'790', N'0', N'A00003', CAST(3.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'790', N'1', N'I00002', CAST(11.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'790', N'2', N'MRP_Item3', CAST(7.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'790', N'3', N'I00007', CAST(6.00000 AS Numeric(10, 5)), N'Open')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'8', N'0', N'A00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'8', N'1', N'B10000', CAST(400.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'80', N'0', N'B10000', CAST(600.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'80', N'1', N'A00002', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'80', N'2', N'A00003', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'80', N'3', N'LM4029MC', CAST(50.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'80', N'4', N'P10001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'80', N'5', N'P10002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'81', N'0', N'S10000', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'81', N'1', N'P10002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'81', N'2', N'P10003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'82', N'0', N'A00004', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'82', N'1', N'A00005', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'83', N'0', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'83', N'1', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'83', N'2', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'84', N'0', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'84', N'1', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'84', N'2', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'85', N'0', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'85', N'1', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'85', N'2', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'86', N'0', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'86', N'1', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'86', N'2', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'87', N'0', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'87', N'1', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'87', N'2', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'88', N'0', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'88', N'1', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'88', N'2', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'89', N'0', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'89', N'1', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'89', N'2', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'9', N'0', N'A00001', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'9', N'1', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'9', N'2', N'LM4029MC', CAST(20.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'90', N'0', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'90', N'1', N'I00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'90', N'2', N'I00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'91', N'0', N'I00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'91', N'1', N'I00010', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'91', N'2', N'I00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'92', N'0', N'I00012', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'92', N'1', N'LM4029', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'92', N'2', N'A00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'93', N'0', N'A00002', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'93', N'1', N'A00003', CAST(8.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'93', N'2', N'A00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'94', N'0', N'A00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'94', N'1', N'C00001', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'94', N'2', N'C00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'95', N'0', N'C00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'95', N'1', N'C00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'95', N'2', N'C00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'96', N'0', N'C00006', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'96', N'1', N'C00007', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'96', N'2', N'C00008', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'97', N'0', N'C00009', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'97', N'1', N'C00010', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'97', N'2', N'C00011', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'98', N'0', N'I00001', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'98', N'1', N'I00002', CAST(10.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'98', N'2', N'I00003', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'99', N'0', N'I00004', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'99', N'1', N'I00005', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SalesOrderDtls] ([OrderID], [LineNum], [ProductSKU], [Qty], [Status]) VALUES (N'99', N'2', N'I00006', CAST(5.00000 AS Numeric(10, 5)), N'Completed')
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'A00001', N'J.B. Officeprint 1420', NULL, CAST(10.00000 AS Numeric(10, 5)), CAST(10.00000 AS Numeric(10, 5)), CAST(10.00000 AS Numeric(10, 5)), CAST(100.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'A00002', N'J.B. Officeprint 1111', NULL, CAST(10.00000 AS Numeric(10, 5)), CAST(10.00000 AS Numeric(10, 5)), CAST(10.00000 AS Numeric(10, 5)), CAST(100.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'A00003', N'J.B. Officeprint 1186', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'A00004', N'Rainbow Color Printer 5.0', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'A00005', N'Rainbow Color Printer 7.5', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'A00006', N'Rainbow 1200 Laser Series', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'B10000', N'Printer Label', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00001', N'Motherboard BTX', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00002', N'Motherboard MicroATX', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00003', N'Quadcore CPU 3.4 GHz', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00004', N'Tower Case with Power supply', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00005', N'WLAN Card', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00006', N'Gigabit Network Card', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00007', N'Hard Disk 3TB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00008', N'Computer Monitor 24" HDMI', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00009', N'Keyboard Comfort USB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00010', N'Mouse USB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00011', N'Memory DDR RAM 8GB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00012', N'Cabinet for external HD', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00013', N'1 TB disk for external HD', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'C00014', N'Laptop case', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'D00001', N'Portable Hard Disk 1TB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'D00002', N'Portable Hard Disk 2TB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'E00001', N'Secondhand Tablets', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00001', N'Blu-Ray Disc 10-Pack', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00002', N'Blu-Ray DL Disc 10-Pack', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00003', N'USB Flashdrive 128GB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00004', N'USB Flashdrive 256GB', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00005', N'J.B. Laptop Batteries X1 series', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00006', N'J.B. Laptop Batteries X2 series', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00007', N'Rainbow Printer 9.5 Inkjet Cartridge', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00008', N'Rainbow Nuance Ink 6-Pack and Photo Paper Kit', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00009', N'SLR PreciseShot PX1500', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00010', N'SLR M-CAM 40C', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00011', N'KG USB Travel Hub', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00012', N'KG PC-to-Mac Transfer Kit', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'I00013', N'SDHC 64 GB CLASS 10', NULL, NULL, NULL, NULL, NULL, NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'L10001', N'Labor Hours Production', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LB0001', N'Daily Service Labor Charge', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LB0002', N'Hourly Service Labor Charge', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029', N'LeMon 4029 Printer', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029ACA', N'LeMon 4029 Printer AC Adapter', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029APCD', N'LeMon 4029 Printer AC Power Cord', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029D', N'LeMon 4029 500 sheet paper drawer', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029MC', N'Memory Chip', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029PH', N'LeMon 4029 Printer Head', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029PS', N'LeMon 4029 Printer Power Supply', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'LM4029SB', N'LeMon 4029 Printer System Board', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_BOM', N'MRP_BOM', NULL, NULL, NULL, NULL, NULL, N'', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Child1', N'MRP_Child1', NULL, NULL, NULL, NULL, NULL, N'', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Child2', N'MRP_Child2', NULL, NULL, NULL, NULL, NULL, N'', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Grandchild', N'MRP_Grandchild', NULL, NULL, NULL, NULL, NULL, N'', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Item1', N'MRP_Item1', NULL, NULL, NULL, NULL, NULL, NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Item2', N'MRP_Item2', NULL, NULL, NULL, NULL, NULL, NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Item3', N'MRP_Item3', NULL, NULL, NULL, NULL, NULL, N'', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Item4', N'MRP_Item4', NULL, NULL, NULL, NULL, NULL, N'', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'MRP_Item5', N'MRP_Item5', NULL, NULL, NULL, NULL, NULL, N'', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'P10001', N'PC - 8x core, DDR 32GB, 2TB HDD', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'P10002', N'PC - 12x core, 64GB, 5 x 150GB SSD', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'P10003', N'PC Set 1', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'P10004', N'PC Set 2', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'P20001', N'4GB Memory Server', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'P20002', N'32GB Memory Server', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'P20003', N'External HD', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'R00001', N'Printer Paper A4 White', NULL, CAST(30.00000 AS Numeric(10, 5)), CAST(21.00000 AS Numeric(10, 5)), CAST(24.00000 AS Numeric(10, 5)), CAST(15.00000 AS Numeric(10, 5)), N'Box', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'R00002', N'Printer Paper A4 Recycled', NULL, CAST(30.00000 AS Numeric(10, 5)), CAST(21.00000 AS Numeric(10, 5)), CAST(4.00000 AS Numeric(10, 5)), CAST(2.50000 AS Numeric(10, 5)), N'Container', CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'S10000', N'Server Point 10000', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'TR0001', N'Travel Expense per 100 miles', NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), CAST(0.00000 AS Numeric(10, 5)), NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'Z00001', N'Tablet PC 64GB Black', NULL, NULL, NULL, NULL, NULL, NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_SkuMaster] ([SKU_ID], [Name], [Description], [PackageWidth], [PackageLength], [PackageHeight], [PackageWeight], [UOM], [MinOrderQty], [MinProdQty]) VALUES (N'Z00002', N'Tablet PC 64GB White', NULL, NULL, NULL, NULL, NULL, NULL, CAST(0.00000 AS Numeric(10, 5)), CAST(1.00000 AS Numeric(10, 5)))
GO
INSERT [dbo].[RMF2_WorkOrder] ([WorkOrderID], [OrderTime], [Status], [ProcessID], [Step], [ResourceID], [EstimateStartTime], [EstimateEndTime], [Deadline], [ActualStartTime], [ActualEndTime], [priority], [ReferenceNo]) VALUES (N'W_00001', CAST(N'2024-02-05T15:00:00.000' AS DateTime), N'Closed', N'32GB Memory Server', 1, N'EQ_R300004', CAST(N'2024-02-05T16:00:00.000' AS DateTime), CAST(N'2024-02-05T20:00:00.000' AS DateTime), CAST(N'2020-06-02T00:00:00.000' AS DateTime), CAST(N'2024-02-05T16:00:00.000' AS DateTime), CAST(N'2024-02-05T19:00:00.000' AS DateTime), 1, N'NA')
GO
INSERT [dbo].[RMF2_WorkOrder] ([WorkOrderID], [OrderTime], [Status], [ProcessID], [Step], [ResourceID], [EstimateStartTime], [EstimateEndTime], [Deadline], [ActualStartTime], [ActualEndTime], [priority], [ReferenceNo]) VALUES (N'W_00001', CAST(N'2024-02-05T15:00:00.000' AS DateTime), N'Closed', N'32GB Memory Server', 2, N'EQ_R300005', CAST(N'2024-02-05T16:00:00.000' AS DateTime), CAST(N'2024-02-05T20:00:00.000' AS DateTime), CAST(N'2024-06-02T00:00:00.000' AS DateTime), CAST(N'2024-02-05T16:00:00.000' AS DateTime), CAST(N'2024-02-05T19:00:00.000' AS DateTime), 1, N'NA')
GO
INSERT [dbo].[RMF2_WorkOrder] ([WorkOrderID], [OrderTime], [Status], [ProcessID], [Step], [ResourceID], [EstimateStartTime], [EstimateEndTime], [Deadline], [ActualStartTime], [ActualEndTime], [priority], [ReferenceNo]) VALUES (N'W_00002', CAST(N'2024-02-04T15:00:00.000' AS DateTime), N'Closed', N'4GB Memory Server', 1, N'EQ_R300004', CAST(N'2024-02-04T15:00:00.000' AS DateTime), CAST(N'2024-02-04T18:00:00.000' AS DateTime), NULL, CAST(N'2024-02-04T15:00:00.000' AS DateTime), CAST(N'2024-02-04T18:00:00.000' AS DateTime), 1, N'NA')
GO
INSERT [dbo].[RMF2_WorkOrderDtls] ([OrderID], [ComponentID], [Lot], [Status], [Qty]) VALUES (N'W_00001', N'C00001', N'LOT_X_01', N'Closed', CAST(1.00000 AS Numeric(18, 5)))
GO
INSERT [dbo].[RMF2_WorkOrderDtls] ([OrderID], [ComponentID], [Lot], [Status], [Qty]) VALUES (N'W_00001', N'C00007', N'LOT_01', N'Closed', CAST(1.00000 AS Numeric(18, 5)))
GO
INSERT [dbo].[RMF2_WorkOrderDtls] ([OrderID], [ComponentID], [Lot], [Status], [Qty]) VALUES (N'W_00001', N'C00011', N'L32987134', N'Closed', CAST(1.00000 AS Numeric(18, 5)))
GO
INSERT [dbo].[RMF2_WorkOrderDtls] ([OrderID], [ComponentID], [Lot], [Status], [Qty]) VALUES (N'W_00002', N'C00001', N'LOT_X_01', N'Closed', CAST(1.00000 AS Numeric(18, 5)))
GO
INSERT [dbo].[RMF2_WorkOrderDtls] ([OrderID], [ComponentID], [Lot], [Status], [Qty]) VALUES (N'W_00002', N'C00007', N'LOT_01', N'Closed', CAST(1.00000 AS Numeric(18, 5)))
GO
INSERT [dbo].[RMF2_WorkOrderDtls] ([OrderID], [ComponentID], [Lot], [Status], [Qty]) VALUES (N'W_00002', N'C00011', N'L32987134', N'Closed', CAST(1.00000 AS Numeric(18, 5)))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'2.02E+15', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_01', N'2030', CAST(301.00000 AS Numeric(10, 5)), CAST(N'2017-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_02', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2017-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_03', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2018-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_04', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2018-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_05', N'2030', CAST(11.00000 AS Numeric(10, 5)), CAST(N'2019-12-31T16:06:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_06', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2019-12-31T16:07:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_07', N'2030', CAST(31.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:03:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_08', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2021-12-31T16:05:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_09', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2021-12-31T16:05:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_10', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2021-12-31T16:05:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_100', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1000', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1001', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1002', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1003', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1004', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1005', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1006', N'2030', CAST(17.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1007', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1008', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1009', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_101', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1010', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1011', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1012', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1013', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1014', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1015', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1016', N'2030', CAST(17.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1017', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1018', N'2030', CAST(6.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1019', N'2030', CAST(7.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_102', N'2030', CAST(142.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1020', N'2030', CAST(31.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1021', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1022', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1023', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1024', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1025', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1026', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1027', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1028', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1029', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_103', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1030', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1031', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1032', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1033', N'2030', CAST(47.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1034', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1035', N'2030', CAST(31.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1036', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1037', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1038', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1039', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_104', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1040', N'2030', CAST(100.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1041', N'2030', CAST(300.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1042', N'2030', CAST(400.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1043', N'2030', CAST(300.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1044', N'2030', CAST(300.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1045', N'2030', CAST(100.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1046', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1047', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1048', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1049', N'2030', CAST(400.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_105', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1050', N'2030', CAST(300.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1051', N'2030', CAST(200.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1052', N'2030', CAST(200.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1053', N'2030', CAST(200.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1054', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1055', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1056', N'2030', CAST(300.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1057', N'2030', CAST(500.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1058', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1059', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_106', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1060', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1061', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1062', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1063', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1064', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1065', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1066', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1067', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1068', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1069', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_107', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1070', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1071', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1072', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1073', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1074', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1075', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1076', N'2030', CAST(19.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1077', N'2030', CAST(6.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1078', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1079', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_108', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1080', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1081', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1082', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1083', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1084', N'2030', CAST(77.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1085', N'2030', CAST(77.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1086', N'2030', CAST(77.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1087', N'2030', CAST(29.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1088', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1089', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_109', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1090', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1091', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1092', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_1093', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_11', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2021-12-31T16:05:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_110', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_111', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_112', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_113', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_114', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_115', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_116', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_117', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_118', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_119', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_12', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2019-12-31T16:07:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_120', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_121', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_122', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_123', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_124', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_125', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_126', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_127', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_128', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_129', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_13', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_130', N'2030', CAST(37.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_131', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_132', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_133', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_134', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_135', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_136', N'2030', CAST(13.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_137', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_138', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_139', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_14', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_140', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_141', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_142', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_143', N'2030', CAST(7.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_144', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_145', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_146', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_147', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_148', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_149', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_15', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_150', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_151', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_152', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_153', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_154', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_155', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_156', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_157', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_158', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_159', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_16', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_160', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_161', N'2030', CAST(21.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_162', N'2030', CAST(44.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_163', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_164', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_165', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_166', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_167', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_168', N'2030', CAST(183.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_169', N'2030', CAST(33.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_17', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_170', N'2030', CAST(86.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_171', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_172', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_173', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_174', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_175', N'2030', CAST(7.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_176', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_177', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_178', N'2030', CAST(33.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_179', N'2030', CAST(31.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_18', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_180', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_181', N'2030', CAST(69.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_182', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_183', N'2030', CAST(13.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_184', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_185', N'2030', CAST(38.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_186', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_187', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_188', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_189', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_19', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_190', N'2030', CAST(81.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_191', N'2030', CAST(27.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_192', N'2030', CAST(19.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_193', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_194', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_195', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_196', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_197', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_198', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_199', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_20', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2020-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_200', N'2030', CAST(33.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_201', N'2030', CAST(11.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_202', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_203', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_204', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_205', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_206', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_207', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_208', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_209', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_21', N'2030', CAST(154.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_210', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_211', N'2030', CAST(61.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_212', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_213', N'2030', CAST(19.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_214', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_215', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_216', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_217', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_218', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_219', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_22', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_220', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_221', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_222', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_223', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_224', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_225', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_226', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_227', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_228', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_229', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_23', N'2030', CAST(52.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_230', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_231', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_232', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_233', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_234', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_235', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_236', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_237', N'2030', CAST(31.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_238', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_239', N'2030', CAST(42.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_24', N'2030', CAST(73.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_240', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_241', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_242', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_243', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_244', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_245', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_246', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_247', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_248', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_249', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_25', N'2030', CAST(161.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_250', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_251', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_252', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_253', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_254', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_255', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_256', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_257', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_258', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_259', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_26', N'2030', CAST(425.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_260', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_261', N'2030', CAST(63.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_262', N'2030', CAST(63.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_263', N'2030', CAST(62.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_264', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_265', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_266', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_267', N'2030', CAST(19.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_268', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_269', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_27', N'2030', CAST(256.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_270', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_271', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_272', N'2030', CAST(45.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_273', N'2030', CAST(7.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_274', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_275', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_276', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_277', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_278', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_279', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_28', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_280', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_281', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_282', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_283', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_284', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_285', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_286', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_287', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_288', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_289', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_29', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:03:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_290', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_291', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_292', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_293', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_294', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_295', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_296', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_297', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_298', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_299', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_30', N'2030', CAST(22.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:04:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_300', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_301', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_302', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_303', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_304', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_305', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_306', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_307', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_308', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_309', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_31', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:04:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_310', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_311', N'2030', CAST(45.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_312', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_313', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_314', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_315', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_316', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_317', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_318', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_319', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_32', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:05:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_320', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_321', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_322', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_323', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_324', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_325', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_326', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_327', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_328', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_329', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_33', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:05:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_330', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_331', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_332', N'2030', CAST(88.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_333', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_334', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_335', N'2030', CAST(6.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_336', N'2030', CAST(45.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_337', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_338', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_339', N'2030', CAST(49.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_34', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:06:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_340', N'2030', CAST(55.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_341', N'2030', CAST(55.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_342', N'2030', CAST(46.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_343', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_344', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_345', N'2030', CAST(68.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_346', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_347', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_348', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_349', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_35', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:06:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_350', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_351', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_352', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_353', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_354', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_355', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_356', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_357', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_358', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_359', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_36', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:06:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_360', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_361', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_362', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_363', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_364', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_365', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_366', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_367', N'2030', CAST(17.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_368', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_369', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_37', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:06:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_370', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_371', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_372', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_373', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_374', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_375', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_376', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_377', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_378', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_379', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_38', N'2030', CAST(11.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:06:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_380', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_381', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_382', N'2030', CAST(47.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_383', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_384', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_385', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_386', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_387', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_388', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_389', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_39', N'2030', CAST(400.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_390', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_391', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_392', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_393', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_394', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_395', N'2030', CAST(38.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_396', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_397', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_398', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_399', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_40', N'2030', CAST(219.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_400', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_401', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_402', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_403', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_404', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_405', N'2030', CAST(34.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_406', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_407', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_408', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_409', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_41', N'2030', CAST(17.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_410', N'2030', CAST(42.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_411', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_412', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_413', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_414', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_415', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_416', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_417', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_418', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_419', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_42', N'2030', CAST(164.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_420', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_421', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_422', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_423', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_424', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_425', N'2030', CAST(42.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_426', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_427', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_428', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_429', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_43', N'2030', CAST(165.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_430', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_431', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_432', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_433', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_434', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_435', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_436', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_437', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_438', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_439', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_44', N'2030', CAST(46.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_440', N'2030', CAST(17.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_441', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_442', N'2030', CAST(44.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_443', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_444', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_445', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_446', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_447', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_448', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_449', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_45', N'2030', CAST(34.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_450', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_451', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_452', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_453', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_454', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_455', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_456', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_457', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_458', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_459', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_46', N'2030', CAST(76.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_460', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_461', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_462', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_463', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_464', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_465', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_466', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_467', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_468', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_469', N'2030', CAST(28.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_47', N'2030', CAST(53.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_470', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_471', N'2030', CAST(68.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_472', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_473', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_474', N'2030', CAST(43.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_475', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_476', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_477', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_478', N'2030', CAST(37.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_479', N'2030', CAST(31.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_48', N'2030', CAST(46.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_480', N'2030', CAST(51.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_481', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_482', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_483', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_484', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_485', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_486', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_487', N'2030', CAST(55.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_488', N'2030', CAST(55.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_489', N'2030', CAST(45.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_49', N'2030', CAST(213.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_490', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_491', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_492', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_493', N'2030', CAST(6.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_494', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_495', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_496', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_497', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_498', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_499', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_50', N'2030', CAST(600.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_500', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_501', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_502', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_503', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_504', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_505', N'2030', CAST(88.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_506', N'2030', CAST(86.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_507', N'2030', CAST(49.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_508', N'2030', CAST(88.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_509', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_51', N'2030', CAST(13.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_510', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_511', N'2030', CAST(75.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_512', N'2030', CAST(75.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_513', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_514', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_515', N'2030', CAST(64.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_516', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_517', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_518', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_519', N'2030', CAST(34.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_52', N'2030', CAST(42.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_520', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_521', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_522', N'2030', CAST(28.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_523', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_524', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_525', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_526', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_527', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_528', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_529', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_53', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_530', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_531', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_532', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_533', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_534', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_535', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_536', N'2030', CAST(54.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_537', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_538', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_539', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_54', N'2030', CAST(42.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_540', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_541', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_542', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_543', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_544', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_545', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_546', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_547', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_548', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_549', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_55', N'2030', CAST(27.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_550', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_551', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_552', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_553', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_554', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_555', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_556', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_557', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_558', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_559', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_56', N'2030', CAST(6.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_560', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_561', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_562', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_563', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_564', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_565', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_566', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_567', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_568', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_569', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_57', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_570', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_571', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_572', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_573', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_574', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_575', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_576', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_577', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_578', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_579', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_58', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_580', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_581', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_582', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_583', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_584', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_585', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_586', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_587', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_588', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_589', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_59', N'2030', CAST(33.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_590', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_591', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_592', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_593', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_594', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_595', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_596', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_597', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_598', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_599', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_60', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_600', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_601', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_602', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_603', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_604', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_605', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_606', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_607', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_608', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_609', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_61', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_610', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_611', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_612', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_613', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_614', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_615', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_616', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_617', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_618', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_619', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_62', N'2030', CAST(31.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_620', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_621', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_622', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_623', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_624', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_625', N'2030', CAST(41.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_626', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_627', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_628', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_629', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_63', N'2030', CAST(27.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_630', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_631', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_632', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_633', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_634', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_635', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_636', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_637', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_638', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_639', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_64', N'2030', CAST(79.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:09:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_640', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:01:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_641', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_642', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_643', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_644', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_645', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_646', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_647', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_648', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_649', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_65', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_650', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_651', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_652', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_653', N'2030', CAST(19.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_654', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_655', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:12:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_656', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_657', N'2030', CAST(28.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_658', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_659', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_66', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_660', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_661', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_662', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_663', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_664', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_665', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_666', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_667', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_668', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_669', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_67', N'2030', CAST(11.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_670', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_671', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_672', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_673', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_674', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_675', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_676', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_677', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_678', N'2030', CAST(39.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_679', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_68', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_680', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_681', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_682', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_683', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_684', N'2030', CAST(33.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_685', N'2030', CAST(90.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_686', N'2030', CAST(90.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_687', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_688', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_689', N'2030', CAST(21.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_69', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_690', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_691', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_692', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_693', N'2030', CAST(90.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_694', N'2030', CAST(90.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_695', N'2030', CAST(81.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_696', N'2030', CAST(64.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_697', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_698', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_699', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_70', N'2030', CAST(28.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_700', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_701', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_702', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_703', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_704', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_705', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_706', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_707', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_708', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_709', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_71', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_710', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_711', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_712', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_713', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_714', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_715', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_716', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_717', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_718', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_719', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_72', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_720', N'2030', CAST(22.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_721', N'2030', CAST(7.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_722', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_723', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_724', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_725', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_726', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_727', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_728', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_729', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_73', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_730', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_731', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_732', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_733', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_734', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_735', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_736', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_737', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_738', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_739', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_74', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_740', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_741', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_742', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_743', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_744', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_745', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_746', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_747', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_748', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_749', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_75', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_750', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_751', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_752', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_753', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_754', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_755', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_756', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_757', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_758', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_759', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_76', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_760', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_761', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_762', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_763', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_764', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_765', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_766', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_767', N'2030', CAST(69.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_768', N'2030', CAST(87.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_769', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_77', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_770', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_771', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_772', N'2030', CAST(96.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_773', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_774', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_775', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_776', N'2030', CAST(33.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_777', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_778', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_779', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_78', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_780', N'2030', CAST(13.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_781', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_782', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_783', N'2030', CAST(68.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_784', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_785', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_786', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_787', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_788', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_789', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_79', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_790', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_791', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_792', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_793', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_794', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_795', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_796', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_797', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_798', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_799', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_80', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_800', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_801', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_802', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_803', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_804', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_805', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_806', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_807', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_808', N'2030', CAST(80.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_809', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_81', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_810', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_811', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_812', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_813', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_814', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_815', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_816', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_817', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_818', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_819', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_82', N'2030', CAST(126.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_820', N'2030', CAST(65.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_821', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_822', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_823', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_824', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_825', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_826', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_827', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_828', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_829', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_83', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_830', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_831', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_832', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_833', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_834', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_835', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_836', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_837', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_838', N'2030', CAST(29.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_839', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_84', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_840', N'2030', CAST(56.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_841', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_842', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_843', N'2030', CAST(4.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_844', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_845', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_846', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_847', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_848', N'2030', CAST(60.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_849', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_85', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_850', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_851', N'2030', CAST(1.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_852', N'2030', CAST(7.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_853', N'2030', CAST(7.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_854', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_855', N'2030', CAST(6.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_856', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_857', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_858', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_859', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_86', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_860', N'2030', CAST(6.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_861', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_862', N'2030', CAST(28.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_863', N'2030', CAST(30.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_864', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_865', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_866', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_867', N'2030', CAST(15.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_868', N'2030', CAST(19.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_869', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_87', N'2030', CAST(28.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_870', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_871', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_872', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_873', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_874', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_875', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_876', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_877', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_878', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_879', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_88', N'2030', CAST(93.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_880', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_881', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_882', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_883', N'2030', CAST(32.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_884', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_885', N'2030', CAST(25.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_886', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_887', N'2030', CAST(100.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_888', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_889', N'2030', CAST(26.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_89', N'2030', CAST(130.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_890', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_891', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_892', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_893', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_894', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_895', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_896', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_897', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_898', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_899', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_90', N'2030', CAST(101.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_900', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_901', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_902', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_903', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_904', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_905', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_906', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_907', N'2030', CAST(50.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_908', N'2030', CAST(8.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_909', N'2030', CAST(42.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_91', N'2030', CAST(22.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_910', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_911', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_912', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_913', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_914', N'2030', CAST(45.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_915', N'2030', CAST(33.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_916', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_917', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_918', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_919', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_92', N'2030', CAST(34.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_920', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_921', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_922', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_923', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_924', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_925', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_926', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_927', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_928', N'2030', CAST(3.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_929', N'2030', CAST(77.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_93', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_930', N'2030', CAST(77.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_931', N'2030', CAST(51.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_932', N'2030', CAST(70.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_933', N'2030', CAST(10.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_934', N'2030', CAST(5.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_935', N'2030', CAST(48.00000 AS Numeric(10, 5)), NULL)
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_936', N'2030', CAST(14.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_937', N'2030', CAST(9.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_938', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_939', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_94', N'2030', CAST(20.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_940', N'2030', CAST(24.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_941', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_942', N'2030', CAST(18.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_943', N'2030', CAST(45.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_944', N'2030', CAST(87.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_945', N'2030', CAST(88.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_946', N'2030', CAST(49.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_947', N'2030', CAST(66.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_948', N'2030', CAST(40.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_949', N'2030', CAST(70.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_95', N'2030', CAST(2.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_950', N'2030', CAST(68.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_951', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_952', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_953', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_954', N'2030', CAST(52.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_955', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_956', N'2030', CAST(16.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_957', N'2030', CAST(12.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_958', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_959', N'2030', CAST(36.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_96', N'2030', CAST(55.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:11:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_960', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_961', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_962', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_963', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_964', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_965', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_966', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_967', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_968', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_969', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_97', N'2030', CAST(119.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:08:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_970', N'2030', CAST(70.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_971', N'2030', CAST(74.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_972', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_973', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_974', N'2030', CAST(72.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_975', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_976', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_977', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_978', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_979', N'2030', CAST(11.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_98', N'2030', CAST(48.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:10:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_980', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_981', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_982', N'2030', CAST(29.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_983', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_984', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_985', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_986', N'2030', CAST(19.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_987', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_988', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_989', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_99', N'2030', CAST(150.00000 AS Numeric(10, 5)), CAST(N'2022-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_990', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_991', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_992', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_993', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_994', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_995', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_996', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_997', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_998', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
INSERT [dbo].[TestInput] ([SerialNo], [Plant], [Qty], [EntryDate]) VALUES (N'SERIAL_999', N'2030', CAST(35.00000 AS Numeric(10, 5)), CAST(N'2023-12-31T16:02:00.000' AS DateTime))
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_RMF2_CustomerMaster]    Script Date: 13/5/2024 1:26:51 pm ******/
CREATE UNIQUE NONCLUSTERED INDEX [IX_RMF2_CustomerMaster] ON [dbo].[RMF2_CustomerMaster]
(
	[CustomerCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_RMF2_ProcessRecipe]    Script Date: 13/5/2024 1:26:51 pm ******/
CREATE NONCLUSTERED INDEX [IX_RMF2_ProcessRecipe] ON [dbo].[RMF2_ProcessRecipe]
(
	[SKU] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[RMF2_SkuMaster] ADD  CONSTRAINT [DF_RMF2_SkuMaster_MinOrderQty]  DEFAULT ((0)) FOR [MinOrderQty]
GO
ALTER TABLE [dbo].[RMF2_SkuMaster] ADD  CONSTRAINT [DF_RMF2_SkuMaster_MinProdQty]  DEFAULT ((1)) FOR [MinProdQty]
GO
ALTER TABLE [dbo].[RMF2_BillOfMaterials]  WITH CHECK ADD  CONSTRAINT [FK_BillOfMaterials_RMF2_SkuMaster] FOREIGN KEY([ParentSKU_ID])
REFERENCES [dbo].[RMF2_SkuMaster] ([SKU_ID])
GO
ALTER TABLE [dbo].[RMF2_BillOfMaterials] CHECK CONSTRAINT [FK_BillOfMaterials_RMF2_SkuMaster]
GO
ALTER TABLE [dbo].[RMF2_BillOfMaterials]  WITH CHECK ADD  CONSTRAINT [FK_BillOfMaterials_RMF2_SkuMaster1] FOREIGN KEY([ComponentSKU])
REFERENCES [dbo].[RMF2_SkuMaster] ([SKU_ID])
GO
ALTER TABLE [dbo].[RMF2_BillOfMaterials] CHECK CONSTRAINT [FK_BillOfMaterials_RMF2_SkuMaster1]
GO
ALTER TABLE [dbo].[RMF2_ProcessRecipe]  WITH CHECK ADD  CONSTRAINT [FK_RMF2_ProcessRecipe_RMF2_SkuMaster] FOREIGN KEY([SKU])
REFERENCES [dbo].[RMF2_SkuMaster] ([SKU_ID])
GO
ALTER TABLE [dbo].[RMF2_ProcessRecipe] CHECK CONSTRAINT [FK_RMF2_ProcessRecipe_RMF2_SkuMaster]
GO
ALTER TABLE [dbo].[RMF2_ResourceMaster]  WITH CHECK ADD  CONSTRAINT [FK_RMF2_ResourceMaster_RMF2_ResourceType] FOREIGN KEY([ResType])
REFERENCES [dbo].[RMF2_ResourceType] ([ResourceType])
GO
ALTER TABLE [dbo].[RMF2_ResourceMaster] CHECK CONSTRAINT [FK_RMF2_ResourceMaster_RMF2_ResourceType]
GO
ALTER TABLE [dbo].[RMF2_ResourceSchedule]  WITH CHECK ADD  CONSTRAINT [FK_ResourceSchedule_RMF2_ResourceMaster] FOREIGN KEY([ResourceID])
REFERENCES [dbo].[RMF2_ResourceMaster] ([ResID])
GO
ALTER TABLE [dbo].[RMF2_ResourceSchedule] CHECK CONSTRAINT [FK_ResourceSchedule_RMF2_ResourceMaster]
GO
ALTER TABLE [dbo].[RMF2_SalesOrder]  WITH CHECK ADD  CONSTRAINT [FK_RMF2_SalesOrder_RMF2_CustomerMaster] FOREIGN KEY([CustomerID])
REFERENCES [dbo].[RMF2_CustomerMaster] ([CustomerCode])
GO
ALTER TABLE [dbo].[RMF2_SalesOrder] CHECK CONSTRAINT [FK_RMF2_SalesOrder_RMF2_CustomerMaster]
GO
ALTER TABLE [dbo].[RMF2_SalesOrderDtls]  WITH CHECK ADD  CONSTRAINT [FK_RMF2_SalesOrderDtls_RMF2_SalesOrder] FOREIGN KEY([OrderID])
REFERENCES [dbo].[RMF2_SalesOrder] ([OrderID])
GO
ALTER TABLE [dbo].[RMF2_SalesOrderDtls] CHECK CONSTRAINT [FK_RMF2_SalesOrderDtls_RMF2_SalesOrder]
GO
ALTER TABLE [dbo].[RMF2_SalesOrderDtls]  WITH CHECK ADD  CONSTRAINT [FK_RMF2_SalesOrderDtls_RMF2_SkuMaster] FOREIGN KEY([ProductSKU])
REFERENCES [dbo].[RMF2_SkuMaster] ([SKU_ID])
GO
ALTER TABLE [dbo].[RMF2_SalesOrderDtls] CHECK CONSTRAINT [FK_RMF2_SalesOrderDtls_RMF2_SkuMaster]
GO
ALTER TABLE [dbo].[RMF2_WorkOrder]  WITH CHECK ADD  CONSTRAINT [FK_RMF2_WorkOrder_RMF2_ProcessRecipe] FOREIGN KEY([ProcessID], [Step])
REFERENCES [dbo].[RMF2_ProcessRecipe] ([ProcessID], [Step])
GO
ALTER TABLE [dbo].[RMF2_WorkOrder] CHECK CONSTRAINT [FK_RMF2_WorkOrder_RMF2_ProcessRecipe]
GO

USE [master]
GO
ALTER DATABASE [RMF2-Database] SET  READ_WRITE 
GO
