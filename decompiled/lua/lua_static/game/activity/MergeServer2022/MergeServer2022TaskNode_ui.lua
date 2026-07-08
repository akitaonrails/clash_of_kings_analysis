----------------------------
-- Author: Elex
-- Date: 2022-08-11 Thursday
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
local MergeServer2022TaskNode_ui = class("MergeServer2022TaskNode_ui")

--#ui propertys


--#function
function MergeServer2022TaskNode_ui:create(owner, viewType, paramTable)
	local ret = MergeServer2022TaskNode_ui.new()
	CustomUtility:LoadUi("MergeServer2022TaskNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MergeServer2022TaskNode_ui:initLang()
	LabelSmoker:setText(self.m_lblTime, "623057")
	LabelSmoker:setText(self.m_lblRewardDes1, "386102")
	LabelSmoker:setText(self.m_lblRewardDes2, "624811")
	LabelSmoker:setText(self.m_lblRewardDes3, "624812")
end

function MergeServer2022TaskNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServer2022TaskNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MergeServer2022TaskNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return MergeServer2022TaskNode_ui

