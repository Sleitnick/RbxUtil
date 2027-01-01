local ServerScriptService = game:GetService("ServerScriptService")

local Test = require(ServerScriptService.TestRunner.Test)

return function(ctx: Test.TestContext)
	local Quaternion = require(script.Parent)

	ctx:Describe("lookRotation", function()
		local directions = {
			Vector3.new(0, 0, 1),
			Vector3.new(1, 0, 1),
			Vector3.new(-1, 0, 1),
			Vector3.new(1, 2, 3),
			Vector3.new(1, 0, 0),
			Vector3.new(0, 0, -1),
			Vector3.new(0.2, 0, -1),
			Vector3.new(-3, 1, -2),
			Vector3.new(0, 1, 0),
			Vector3.new(0, -1, 0),
		}

		ctx:Test("should return a unit quaternion", function()
			for _, direction in directions do
				ctx:Expect(Quaternion.lookRotation(direction):Magnitude()):ToBeNear(1, 1e-4)
			end
		end)

		ctx:Test("should rotate the Z axis to the forward direction", function()
			for _, direction in directions do
				local rotated = Quaternion.lookRotation(direction) * Vector3.zAxis
				ctx:Expect((rotated - direction.Unit).Magnitude):ToBeNear(0, 1e-4)
			end
		end)

		ctx:Test("should keep the given upwards direction", function()
			local upwards = Vector3.new(1, 1, 0).Unit
			local quat = Quaternion.lookRotation(Vector3.zAxis, upwards)
			ctx:Expect(((quat * Vector3.yAxis) - upwards).Magnitude):ToBeNear(0, 1e-4)
		end)

		ctx:Test("should return a unit quaternion if forward and upwards are parallel", function()
			for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
				local quat = Quaternion.lookRotation(axis, axis)
				ctx:Expect(quat:Magnitude()):ToBeNear(1, 1e-4)
				ctx:Expect(((quat * Vector3.zAxis) - axis).Magnitude):ToBeNear(0, 1e-4)
			end
		end)
	end)
end
