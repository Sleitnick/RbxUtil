local ServerScriptService = game:GetService("ServerScriptService")

local Test = require(ServerScriptService.TestRunner.Test)

return function(ctx: Test.TestContext)
	local ClientRemoteProperty = require(script.Parent.ClientRemoteProperty)
	local Signal = require(script.Parent.Parent.Parent.Signal)

	ctx:Describe("ClientRemoteProperty", function()
		local remote, property

		ctx:BeforeEach(function()
			-- OnClientEvent can't be used on the server, where the tests run
			remote = { OnClientEvent = Signal.new(), FireServer = function() end }
			property = ClientRemoteProperty.new(remote :: any)
		end)

		ctx:AfterEach(function()
			property:Destroy()
		end)

		ctx:Test("should observe the current value", function()
			local values = {}
			remote.OnClientEvent:Fire("a")
			property:Observe(function(value)
				table.insert(values, value)
			end)
			task.wait()
			ctx:Expect(table.concat(values, " ")):ToBe("a")
		end)

		ctx:Test("should not observe an old value after a newer one", function()
			local values = {}
			remote.OnClientEvent:Fire("old")
			property:Observe(function(value)
				table.insert(values, value)
			end)
			remote.OnClientEvent:Fire("new")
			task.wait()
			ctx:Expect(table.find(values, "old")):ToBeNil()
			ctx:Expect(values[#values]):ToBe("new")
		end)
	end)
end
