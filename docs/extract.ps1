param([string]$Port, [string]$OutDir)
Add-Type -Path "C:\Program Files\Microsoft Power BI Desktop\bin\Microsoft.PowerBI.AdomdClient.dll"
$conn = New-Object Microsoft.AnalysisServices.AdomdClient.AdomdConnection("Data Source=localhost:$Port")
$conn.Open()

function Export-Dax([string]$name, [string]$dax) {
  $cmd = $conn.CreateCommand(); $cmd.CommandText = $dax
  $r = $cmd.ExecuteReader()
  $cols = @(); for ($i=0; $i -lt $r.FieldCount; $i++) { $n = $r.GetName($i); if ($n -match '\[(.+)\]$') { $n = $Matches[1] }; $cols += $n }
  $rows = New-Object System.Collections.ArrayList
  while ($r.Read()) {
    $row = @(); for ($i=0; $i -lt $r.FieldCount; $i++) {
      $v = $r.GetValue($i)
      if ($v -is [DBNull] -or $v -eq $null) { $row += $null }
      elseif ($v -is [datetime]) { $row += $v.ToString('yyyy-MM-dd') }
      else { $row += $v }
    }
    [void]$rows.Add($row)
  }
  $r.Close()
  $obj = [ordered]@{ cols = $cols; rows = $rows }
  ($obj | ConvertTo-Json -Depth 4 -Compress) | Out-File -Encoding utf8 (Join-Path $OutDir "$name.json")
  "$name : $($rows.Count) rows"
}

Export-Dax "sales" @"
EVALUATE SELECTCOLUMNS(Sales,
 "id",Sales[OrderID],"d",Sales[OrderDate],"c",Sales[CustomerID],"p",Sales[ProductID],"r",Sales[RegionID],
 "q",Sales[Quantity],"up",Sales[UnitPrice],"disc",Sales[Discount],"ts",Sales[TotalSales],
 "pay",Sales[PaymentMethod],"ch",Sales[SalesChannel],"st",Sales[OrderStatus])
"@
Export-Dax "customers" "EVALUATE SELECTCOLUMNS(Customers,""c"",Customers[CustomerID],""g"",Customers[Gender],""dob"",Customers[DateOfBirth],""seg"",Customers[Segment],""tier"",Customers[LoyaltyTier],""join"",Customers[JoinDate],""r"",Customers[RegionID],""opt"",Customers[MarketingOptIn])"
Export-Dax "products" "EVALUATE SELECTCOLUMNS(Products,""p"",Products[ProductID],""name"",Products[ProductName],""cat"",Products[Category],""sub"",Products[SubCategory],""brand"",Products[Brand],""cost"",Products[UnitCost],""list"",Products[ListPrice],""active"",Products[IsActive])"
Export-Dax "regions" "EVALUATE SELECTCOLUMNS(Regions,""r"",Regions[RegionID],""name"",Regions[RegionName],""th"",Regions[RegionNameTH],""zone"",Regions[Zone],""fmt"",Regions[StoreFormat],""stores"",Regions[StoreCount],""pop"",Regions[PopulationMillions],""t25"",Regions[SalesTarget2025],""t26"",Regions[SalesTarget2026])"
Export-Dax "corr" "EVALUATE SUMMARIZECOLUMNS('Correction Log'[Sheet],'Correction Log'[Column],'Correction Log'[IssueType],""n"",COUNTROWS('Correction Log'))"
Export-Dax "dups" "EVALUATE 'Removed Duplicates'"
$conn.Close()
