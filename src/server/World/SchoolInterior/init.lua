--!strict
-- Entry point for Pencilbrook School's walkable interior.
-- Keeps the existing brick school exterior, clock tower, approach, and maths_exam prompt intact.

local P = require(script.Parent.Primitives)
local ReceptionAndCorridor = require(script.ReceptionAndCorridor)
local ClassroomAndLibrary = require(script.ClassroomAndLibrary)

local SchoolInterior = {}

function SchoolInterior.build(school: Model): Model
	ReceptionAndCorridor.buildHollowShell(school)

	local interior = P.model(school, "SchoolInterior")
	ReceptionAndCorridor.buildReception(interior)
	ReceptionAndCorridor.buildLockerCorridor(interior)
	ClassroomAndLibrary.buildMathsClassroom(interior)
	ClassroomAndLibrary.buildLibrary(interior)
	return interior
end

return SchoolInterior
