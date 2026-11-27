extends RefCounted

const SCALE := 2
const CELLS_PER_BLOCK := SCALE * SCALE * SCALE
const TAG_WEIGHT := CELLS_PER_BLOCK + 1


static func reduce(dimensions: Vector3i, voxels: PackedByteArray, tags: PackedByteArray, parts: PackedByteArray, part_count: int, palette_size: int) -> Dictionary:
	var compact_dimensions := (dimensions + Vector3i.ONE) / SCALE
	var compact_size := compact_dimensions.x * compact_dimensions.y * compact_dimensions.z
	var compact_voxels := PackedByteArray()
	var compact_tags := PackedByteArray()
	var compact_parts := PackedByteArray()
	compact_voxels.resize(compact_size)
	compact_tags.resize(compact_size)
	compact_parts.resize(compact_size)
	var sources := PackedInt32Array()
	sources.resize(CELLS_PER_BLOCK)
	var part_scores := PackedByteArray()
	part_scores.resize(part_count)
	var material_votes := PackedByteArray()
	material_votes.resize(palette_size)
	var compact_index := 0
	var plane := dimensions.x * dimensions.y
	for z in range(0, dimensions.z, SCALE):
		for y in range(0, dimensions.y, SCALE):
			for x in range(0, dimensions.x, SCALE):
				var source_count := 0
				for dz in range(mini(SCALE, dimensions.z - z)):
					for dy in range(mini(SCALE, dimensions.y - y)):
						var first := x + (y + dy) * dimensions.x + (z + dz) * plane
						for index in range(first, first + mini(SCALE, dimensions.x - x)):
							if voxels[index] == 0: continue
							sources[source_count] = index
							source_count += 1
				if source_count > 0:
					# Give a tagged joint its authored moving part even when the
					# adjacent hull contributes more cells to this block.
					part_scores.fill(0)
					var combined_tags := 0
					for offset in range(source_count):
						var index := sources[offset]
						var flags := int(tags[index])
						combined_tags |= flags
						part_scores[parts[index]] += TAG_WEIGHT if flags != 0 else 1
					var selected_part := int(parts[sources[0]])
					for offset in range(1, source_count):
						var candidate := int(parts[sources[offset]])
						if part_scores[candidate] > part_scores[selected_part]: selected_part = candidate
					material_votes.fill(0)
					var material := 0
					for offset in range(source_count):
						var index := sources[offset]
						if int(parts[index]) != selected_part: continue
						var candidate := int(voxels[index])
						material_votes[candidate] += 1
						if material_votes[candidate] > material_votes[material]: material = candidate
					compact_voxels[compact_index] = material
					compact_tags[compact_index] = combined_tags
					compact_parts[compact_index] = selected_part
				compact_index += 1
	return {"dimensions": compact_dimensions, "voxels": compact_voxels, "tags": compact_tags, "parts": compact_parts}
