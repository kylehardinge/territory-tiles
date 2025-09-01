local tables = {}

tables.highways = osm2pgsql.define_way_table("highways", {
	{ column = "geom", type = "linestring", not_null = true },
	{ column = "class", type = "text" },
	{ column = "name", type = "text" },
	{ column = "ref", type = "text" },
}, { schema = "public" })

tables.buildings = osm2pgsql.define_area_table("buildings", {
	{ column = "geom", type = "multipolygon", not_null = true },
	{ column = "levels", type = "int" },
	{ column = "name", type = "text" },
}, { schema = "public" })

tables.addresses = osm2pgsql.define_node_table("addresses", {
	{ column = "geom", type = "point", not_null = true },
	{ column = "housenumber", type = "text" },
	{ column = "street", type = "text" },
	{ column = "unit", type = "text" },
	{ column = "city", type = "text" },
	{ column = "postcode", type = "text" },
}, { schema = "public" })

function osm2pgsql.process_way(object)
	if object.tags.highway then
		tables.highways:insert({
			geom = object:as_linestring(),
			class = object.tags.highway,
			name = object.tags.name,
			ref = object.tags.ref,
		})
	end
end

function osm2pgsql.process_relation(object)
	if object.tags.type == "multipolygon" and object.tags.building then
		tables.buildings:insert({
			geom = object:as_multipolygon(),
			levels = tonumber(object.tags["building:levels"]),
			name = object.tags.name,
		})
	end
end

function osm2pgsql.process_area(object)
	if object.tags.building then
		tables.buildings:insert({
			geom = object:as_multipolygon(),
			levels = tonumber(object.tags["building:levels"]),
			name = object.tags.name,
		})
	end
end

function osm2pgsql.process_node(object)
	if object.tags["addr:housenumber"] then
		tables.addresses:insert({
			geom = object:as_point(),
			housenumber = object.tags["addr:housenumber"],
			street = object.tags["addr:street"],
			unit = object.tags["addr:unit"],
			city = object.tags["addr:city"],
			postcode = object.tags["addr:postcode"],
		})
	end
end
