

local ftestview_vs = class("ftestview_vs", Drequire("game.blueprint.system.BaseVS"))

function ftestview_vs:create(owner)
    local ret = ftestview_vs.new()
    ret.owner = owner
    return ret
end

function ftestview_vs:ctor()
    self.super:ctor()
    
    self.nodeMap['9'] = Drequire("game.blueprint.nodes.TestNode").new()
    self.nodeMap['9']:Definition("9" , self.eventBus)

    self.nodeMap['11'] = Drequire("game.blueprint.nodes.GoodNode").new()
    self.nodeMap['11']:Definition("11", self.eventBus)
    self.nodeMap['11'].value = 77

    self.nodeMap['13'] = Drequire("game.blueprint.nodes.TestNode").new()
    self.nodeMap['13']:Definition("13", self.eventBus)
    self.nodeMap['13'].maxNum = 0

    self.nodeMap['99'] = Drequire("game.blueprint.nodes.ValueTestNode").new()
    self.nodeMap['99']:Definition("99", self.eventBus)
    self.nodeMap['99']:setValueWithKey("btnLabel", "fasdfasdfas")

    -------------------------------

    self.ControlConnectionMap["9"] = { sourceUnit="9", sourceKey = "trigger",  destinationUnit="13", destinationKey = "inputTrigger" }
    self.ControlConnectionMap["8"] = { sourceUnit="13", sourceKey = "outputTrigger",  destinationUnit="11", destinationKey = "inputTrigger" }
    self.ControlConnectionMap["81"] = { sourceUnit="11", sourceKey = "outputTrigger",  destinationUnit="99", destinationKey = "inputTrigger" }


    -------------------------------

    self.ValueConnectionMap["11"] = { sourceUnit="11", sourceKey="output", destinationUnit="13", destinationKey="maxNum" }
    self.ValueConnectionMap["13"] = { sourceUnit="13", sourceKey="rel", destinationUnit="15", destinationKey="a" }
    self.ValueConnectionMap["44"] = { sourceUnit="11", sourceKey="ttt", destinationUnit="99", destinationKey="iiv" }
end




return ftestview_vs