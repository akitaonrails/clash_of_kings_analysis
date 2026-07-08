local testaaaa_vs = class("testaaaa_vs", Drequire("game.blueprint.system.BaseVS"))
function testaaaa_vs:create(owner)
	local ret = testaaaa_vs.new()
	ret.super:setOwner( owner )
	return ret
end

function testaaaa_vs:ctor()
	self.super:ctor()

	self.nodeMap["9"] = Drequire("game.blueprint.nodes.OnInitEventNode").new()
	self.nodeMap["9"]:Definition("9" , self.eventBus)
	
	self.nodeMap["11"] = Drequire("game.blueprint.nodes.ButtonSetTitleNode").new()
	self.nodeMap["11"]:Definition("11" , self.eventBus)
	self.nodeMap["11"]:setValueWithKey("btnLabel", "")
	self.nodeMap["11"]:setValueWithKey("assignmentVar", "button")
	
	self.nodeMap["13"] = Drequire("game.blueprint.nodes.StringNode").new()
	self.nodeMap["13"]:Definition("13" , self.eventBus)
	self.nodeMap["13"]:setValueWithKey("inputStr", "hghghghg")
	

	self.ControlConnectionMap["1"] = { sourceUnit="9", sourceKey = "outputTrigger",  destinationUnit="11", destinationKey = "inputTrigger" }
	
	self.ValueConnectionMap["2"] = { sourceUnit="13", sourceKey = "outputStr",  destinationUnit="11", destinationKey = "btnLabel" }
	
end

return testaaaa_vs