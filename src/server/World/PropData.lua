--!strict

-- Generated from handoff-B/donor-export/suburban_study_props.json, which was
-- serialized from Workspace.TemplateDonors.SuburbanStudy_Donor (Roblox package
-- 108421953981709 v1). UnionOperations are reproduced as same-size primitive
-- blocks so every prop is rebuildable from source without the donor folder.
-- Positions are relative to each prop's bounding-box centre.

export type PartSpec = {
	name: string,
	className: string,
	size: { number },
	cframe: { number },
	colour: { number },
	material: string,
	transparency: number,
	canCollide: boolean,
	mesh: { [string]: any }?,
}

export type PropSpec = { size: { number }, parts: { PartSpec } }

local PropData: { [string]: PropSpec } = {
	Book = {
		size = { 1.2, 0.6, 1.6 },
		parts = {
			{ name = "Book", className = "Part", size = { 1.2, 0.6, 1.6 }, cframe = { 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 163, 162, 165 }, material = "Plastic", transparency = 0, canCollide = true, mesh = { kind = "SpecialMesh", scale = { 0.6, 0.6, 0.6 }, offset = { 0, 0, 0 }, meshType = "FileMesh", meshId = "rbxassetid://1136139", textureId = "rbxassetid://4639675" } },
		},
	},
	Bench = {
		size = { 3.2, 1.4, 1.6 },
		parts = {
			{ name = "Part", className = "Part", size = { 0.2, 1, 0.2 }, cframe = { 1.3, -0.2, -0.5, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 1.2, 0.2, 1 }, cframe = { 0, 0.6, -0.3, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 1, 0.2, 1.6 }, cframe = { 1.1, 0.6, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 1, 0.2, 1.6 }, cframe = { -1.1, 0.6, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 2.8, 0.2, 1.2 }, cframe = { 0, 0.4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Seat", className = "Seat", size = { 1.2, 0.2, 0.4 }, cframe = { 0, 0.6, 0.4, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 0.2, 1, 0.2 }, cframe = { 1.3, -0.2, 0.5, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 0.2, 1, 0.2 }, cframe = { -1.3, -0.2, 0.5, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 1.2, 0.2, 0.2 }, cframe = { 0, 0.6, 0.7, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 0.2, 1, 0.2 }, cframe = { -1.3, -0.2, -0.5, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 86, 66, 54 }, material = "Wood", transparency = 0, canCollide = true },
		},
	},
	Bookshelf = {
		size = { 17.2, 8.8, 3 },
		parts = {
			{ name = "Part", className = "Part", size = { 17.2, 0.2, 2.8 }, cframe = { 0, -3.9, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 17.2, 0.4, 3 }, cframe = { 0, -4.2, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 2.6, 0.4, 7.8 }, cframe = { 8.4, 0.1, 0.2, 0, -1, 0, 0, 0, 1, -1, 0, 0 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 16.4, 0.2, 2.2 }, cframe = { 0, -1.9, 0.2, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 16.4, 0.2, 2.2 }, cframe = { 0, 0.1, 0.2, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 16.4, 0.2, 2.2 }, cframe = { 0, 2.1, 0.2, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 2.4, 0.4, 7.8 }, cframe = { 3.2, 0.1, 0.1, 0, -1, 0, 0, 0, 1, -1, 0, 0 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 17.2, 0.4, 2.8 }, cframe = { 0, 4.2, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 2.4, 0.4, 7.8 }, cframe = { -3.2, 0.1, 0.1, 0, -1, 0, 0, 0, 1, -1, 0, 0 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 2.6, 0.4, 7.8 }, cframe = { -8.4, 0.1, 0.2, 0, -1, 0, 0, 0, 1, -1, 0, 0 }, colour = { 124, 92, 70 }, material = "Wood", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 16.4, 7.8, 0.2 }, cframe = { 0, 0.1, 1.4, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 199, 172, 120 }, material = "Wood", transparency = 0, canCollide = true },
		},
	},
	BrickMailbox = {
		size = { 2.812, 5.312, 2.3 },
		parts = {
			{ name = "Interactive", className = "Part", size = { 1.2, 1, 0.2 }, cframe = { 0, 0.844, -1.05, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "Metal", transparency = 0, canCollide = true, mesh = { kind = "BlockMesh", scale = { 1, 1, 0.4 }, offset = { 0, 0, 0.06 } } },
			{ name = "Interactive", className = "Part", size = { 0.2, 0.4, 0.2 }, cframe = { 0, 1.244, -1.05, 0, -1, 0, 1, 0, 0, 0, 0, 1 }, colour = { 105, 102, 92 }, material = "Metal", transparency = 0, canCollide = true, mesh = { kind = "CylinderMesh", scale = { 1, 1, 1 }, offset = { 0, 0, 0 } } },
			{ name = "Hinge", className = "Part", size = { 0.8, 0.2, 0.2 }, cframe = { 0, 0.444, -0.95, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "Metal", transparency = 1, canCollide = true },
			{ name = "Mailbox", className = "Part", size = { 1.2, 1, 1.8 }, cframe = { 0, 0.844, -0.05, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "Metal", transparency = 0, canCollide = true }, -- donor UnionOperation
			{ name = "Part", className = "Part", size = { 2, 3, 2 }, cframe = { 0, -1.156, 0.05, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 150, 85, 85 }, material = "Brick", transparency = 0, canCollide = true },
			{ name = "NumberPart", className = "Part", size = { 0.4, 0.6, 0.2 }, cframe = { 0.3, -0.156, -0.9, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 171, 168, 158 }, material = "Sand", transparency = 0, canCollide = true, mesh = { kind = "BlockMesh", scale = { 0.9, 0.9, 1 }, offset = { 0, 0, 0 } } },
			{ name = "NumberPart", className = "Part", size = { 0.4, 0.6, 0.2 }, cframe = { 0.1, -0.756, -0.9, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 171, 168, 158 }, material = "Sand", transparency = 0, canCollide = true, mesh = { kind = "BlockMesh", scale = { 0.9, 0.9, 1 }, offset = { 0, 0, 0 } } },
			{ name = "NumberPart", className = "Part", size = { 0.4, 0.6, 0.2 }, cframe = { -0.1, -1.356, -0.9, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 171, 168, 158 }, material = "Sand", transparency = 0, canCollide = true, mesh = { kind = "BlockMesh", scale = { 0.9, 0.9, 1 }, offset = { 0, 0, 0 } } },
			{ name = "Part", className = "Part", size = { 1.8, 0.4, 2.2 }, cframe = { -0.578, 1.938, 0.05, 0.781, -0.625, 0, 0.625, 0.781, 0, 0, 0, 1 }, colour = { 150, 85, 85 }, material = "Brick", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 1.8, 2.2, 0.4 }, cframe = { 0.578, 1.937, 0.05, 0.781, 0, 0.625, -0.625, 0, 0.781, 0, -1, 0 }, colour = { 150, 85, 85 }, material = "Brick", transparency = 0, canCollide = true },
			{ name = "NumberPart", className = "Part", size = { 0.4, 0.6, 0.2 }, cframe = { -0.3, -1.956, -0.9, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 171, 168, 158 }, material = "Sand", transparency = 0, canCollide = true, mesh = { kind = "BlockMesh", scale = { 0.9, 0.9, 1 }, offset = { 0, 0, 0 } } },
			{ name = "Union", className = "Part", size = { 2, 0.8, 2 }, cframe = { 0, 1.744, 0.05, 0, 0, -1, 0, 1, 0, 1, 0, 0 }, colour = { 150, 85, 85 }, material = "Brick", transparency = 0, canCollide = true }, -- donor UnionOperation
			{ name = "Union", className = "Part", size = { 2, 1, 2 }, cframe = { 0, 0.844, 0.05, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 150, 85, 85 }, material = "Brick", transparency = 0, canCollide = true }, -- donor UnionOperation
		},
	},
	Blender = {
		size = { 1.245, 2.3, 1.4 },
		parts = {
			{ name = "Union", className = "Part", size = { 0.9, 1.25, 1.2 }, cframe = { -0.023, 0.35, -0.075, 1, 0, 0, 0, 0, 1, 0, -1, 0 }, colour = { 199, 212, 228 }, material = "Ice", transparency = 0.6, canCollide = true }, -- donor UnionOperation
			{ name = "Union", className = "Part", size = { 1, 0.12, 1 }, cframe = { -0.023, 1.01, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true }, -- donor UnionOperation
			{ name = "Part", className = "Part", size = { 0.6, 0.2, 0.6 }, cframe = { -0.023, 1.05, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 199, 212, 228 }, material = "Ice", transparency = 0.6, canCollide = true, mesh = { kind = "CylinderMesh", scale = { 1, 1, 1 }, offset = { 0, 0, 0 } } },
			{ name = "Wedge", className = "WedgePart", size = { 0.8, 0.6, 0.2 }, cframe = { 0.477, -0.65, 0.1, 0, 0, -1, 0, 1, 0, 1, 0, 0 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 0.8, 0.2, 0.8 }, cframe = { -0.023, -0.35, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true, mesh = { kind = "CylinderMesh", scale = { 1, 1, 1 }, offset = { 0, 0, 0 } } },
			{ name = "Union", className = "Part", size = { 0.2, 0.6, 0.2 }, cframe = { 0.477, -0.65, -0.4, -1, 0, 0, 0, 1, 0, 0, 0, -1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true }, -- donor UnionOperation
			{ name = "Wedge", className = "WedgePart", size = { 0.8, 0.6, 0.2 }, cframe = { -0.023, -0.65, -0.4, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 1.2, 0.2, 1.2 }, cframe = { -0.023, -1.05, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true },
			{ name = "Union", className = "Part", size = { 0.2, 0.6, 0.2 }, cframe = { -0.523, -0.65, -0.4, 0, 0, -1, 0, 1, 0, 1, 0, 0 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true }, -- donor UnionOperation
			{ name = "Union", className = "Part", size = { 0.2, 0.6, 0.2 }, cframe = { -0.523, -0.65, 0.6, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true }, -- donor UnionOperation
			{ name = "Wedge", className = "WedgePart", size = { 0.8, 0.6, 0.2 }, cframe = { -0.023, -0.65, 0.6, -1, 0, 0, 0, 1, 0, 0, 0, -1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true },
			{ name = "Union", className = "Part", size = { 0.2, 0.6, 0.2 }, cframe = { 0.477, -0.65, 0.6, 0, 0, 1, 0, 1, 0, -1, 0, 0 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true }, -- donor UnionOperation
			{ name = "Wedge", className = "WedgePart", size = { 0.8, 0.6, 0.2 }, cframe = { -0.523, -0.65, 0.1, 0, 0, 1, 0, 1, 0, -1, 0, 0 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true },
			{ name = "Part", className = "Part", size = { 0.8, 0.8, 0.8 }, cframe = { -0.023, -0.75, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 27, 42, 53 }, material = "SmoothPlastic", transparency = 0, canCollide = true },
			{ name = "Display", className = "Part", size = { 0.2, 0.2, 0.4 }, cframe = { 0.356, -0.6, 0.1, 0.949, -0.316, 0, 0.316, 0.949, 0, 0, 0, 1 }, colour = { 4, 175, 236 }, material = "Ice", transparency = 0.1, canCollide = true, mesh = { kind = "BlockMesh", scale = { 1, 0.6, 1 }, offset = { 0, 0, 0 } } },
			{ name = "OnButton", className = "Part", size = { 0.2, 0.2, 0.2 }, cframe = { 0.496, -0.824, 0.3, -0.316, -0.949, 0, 0.949, -0.316, 0, 0, 0, 1 }, colour = { 75, 151, 75 }, material = "SmoothPlastic", transparency = 0, canCollide = true, mesh = { kind = "CylinderMesh", scale = { 1, 1, 1 }, offset = { 0, 0, 0 } } },
			{ name = "OffButton", className = "Part", size = { 0.2, 0.2, 0.2 }, cframe = { 0.458, -0.836, -0.1, -0.316, -0.949, 0, 0.949, -0.316, 0, 0, 0, 1 }, colour = { 151, 0, 0 }, material = "SmoothPlastic", transparency = 0, canCollide = true, mesh = { kind = "CylinderMesh", scale = { 1, 1, 1 }, offset = { 0, 0, 0 } } },
			{ name = "Part", className = "Part", size = { 0.2, 0.2, 0.2 }, cframe = { -0.023, -0.2, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 149, 137, 136 }, material = "SmoothPlastic", transparency = 0, canCollide = true, mesh = { kind = "CylinderMesh", scale = { 0.4, 1, 0.4 }, offset = { 0, 0, 0 } } },
			{ name = "Blade", className = "Part", size = { 0.6, 0.2, 0.2 }, cframe = { -0.023, -0.15, 0.1, 1, 0, 0, 0, 1, 0, 0, 0, 1 }, colour = { 149, 137, 136 }, material = "SmoothPlastic", transparency = 0, canCollide = true, mesh = { kind = "BlockMesh", scale = { 1, 0.1, 0.6 }, offset = { 0, 0, 0 } } },
		},
	},
}

return PropData
