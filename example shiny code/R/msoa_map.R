make_msoa_map <- function(
#arguments to the function
  con_outline,
  msoa_outline,
  msoa_column,
  msoa_boundary_column
) {
  percentiles <- c(0.1, 0.25, 0.5, 0.75, 0.9) #percentiles for the data bins

  #construct a hover label out of data attached to each MSOA - name and EPC rating
  msoa_outline$msoa_label <- paste0(
    msoa_outline$Name,
    "<br>EPC: ",
    format(round(msoa_outline$EPC, 1), nsmall = 1)
  )
  
  #code to create data bins, using percentiles (defined above) and a min/max of the data column
  value_bins <- c(
    min(msoa_column, na.rm = TRUE),
    quantile(
      msoa_column,
      probs = percentiles,
      na.rm = TRUE
    ),
    max(msoa_column, na.rm = TRUE)
  )

  #create the palette using the bins defined above
  bin_pal <- colorBin(
    "viridis",
    msoa_column,
    bins = value_bins,
    reverse = TRUE
  )

  leaflet(
    options = leafletOptions(
      attributionControl = FALSE,
      minZoom = 8,
      maxZoom = 14
    )
  ) |>

    #code to add in the basemap from Carto
    addTiles(
      urlTemplate = "https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png?key=cb1_335f_1_f476a5e771eef88937cf7cc5",
      attribution = '<a href="https://carto.com/">CARTO</a>'
    ) |>

    #MSOA polygons
    addPolygons(
      data = msoa_outline,
      color = "#ffffff", #outline colour
      weight = 0.5, #outline weight
      smoothFactor = 0, #simplification of boudnaries
      opacity = 1, #outline opacity
      fillOpacity = 0.7, #fill opacity
      fillColor = ~ bin_pal(msoa_boundary_column), #instruction to calculate the fill colour by applying the palette to a data column
    ) |>
#add constituency outline
    addPolygons(
      data = con_outline,
      color = "#666666",
      weight = 3,
      opacity = 1,
      fillOpacity = 0,
      smoothFactor = 0
    ) |>
    #add another MSOA outline layer - this is just for labels and has no other appearance - we do this because labels have to be on the top layer
    addPolygons(
      data = msoa_outline,
      opacity = 0,
      fillOpacity = 0,
      label = ~lapply(msoa_label, HTML),
      labelOptions = labelOptions(
        style = list(
          "color" = "black",
          "font-family" = "Open Sans",
          "font-weight" = "bold",
          "font-size" = "13px",
          "border-color" = "rgba(0,0,0,0.5)"
        )
      ),
      group = "msoas"
    ) |>
    addLegend(
      "topleft",
      pal = bin_pal,
      msoa_boundary_column,
      title = "",
      opacity = 1,
      labFormat = labelFormat(digits = 1)
    )
}
