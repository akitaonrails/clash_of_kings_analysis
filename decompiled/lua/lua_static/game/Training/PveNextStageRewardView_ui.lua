----------------------------
-- Author: Elex
-- Date: 2018-04-18 19:11:33
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local PveNextStageRewardView_ui = class("PveNextStageRewardView_ui")

--#ui propertys


--#function
function PveNextStageRewardView_ui:create(owner, viewType)
	local ret = PveNextStageRewardView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("PveNextStageRewardView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveNextStageRewardView_ui:initLang()
end

function PveNextStageRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveNextStageRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveNextStageRewardView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return PveNextStageRewardView_ui

